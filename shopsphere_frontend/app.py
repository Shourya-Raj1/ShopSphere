import os
import secrets
from functools import wraps
from flask import Flask, render_template, request, redirect, url_for, session, flash, abort
import mysql.connector
from dotenv import load_dotenv
from pathlib import Path

load_dotenv(Path(__file__).with_name(".env"))
app = Flask(__name__)
app.secret_key = os.getenv('FLASK_SECRET_KEY') or secrets.token_hex(32)
app.config.update(SESSION_COOKIE_HTTPONLY=True, SESSION_COOKIE_SAMESITE='Lax')
ROLES = {'customer': 'shop_customer', 'seller': 'shop_seller', 'manager': 'shop_manager'}

def connect(role):
    return mysql.connector.connect(host=os.getenv('DB_HOST','localhost'), port=int(os.getenv('DB_PORT','3306')), database='shopsphere', user=ROLES[role], password=os.environ[f'DB_{role.upper()}_PASSWORD'])

def query(role, sql, args=()):
    db = connect(role)
    try:
        cur = db.cursor(dictionary=True)
        cur.execute(sql, args)
        return cur.fetchall()
    finally:
        db.close()

def procedure(role, name, args):
    db = connect(role)
    try:
        cur = db.cursor(dictionary=True)
        cur.callproc(name, args)
        rows = [row for result in cur.stored_results() for row in result.fetchall()]
        db.commit()
        return rows
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()

@app.before_request
def csrf():
    if 'csrf' not in session: session['csrf'] = secrets.token_hex(24)
    if request.method == 'POST' and not secrets.compare_digest(request.form.get('csrf',''), session['csrf']): abort(400)

def require(role):
    def decorator(fn):
        @wraps(fn)
        def wrapped(*args, **kwargs):
            if session.get('role') != role: return redirect(url_for('login'))
            return fn(*args, **kwargs)
        return wrapped
    return decorator

@app.route('/')
def home():
    return redirect(url_for(session.get('role') if session.get('role') in ROLES else 'login'))

@app.route('/login', methods=['GET','POST'])
def login():
    if request.method == 'POST':
        role = request.form.get('role','')
        expected = os.getenv(f'DB_{role.upper()}_PASSWORD','') if role in ROLES else ''
        if expected and secrets.compare_digest(expected, request.form.get('password','')):
            try:
                db = connect(role); db.close()
                session.clear(); session['role'] = role; session['csrf'] = secrets.token_hex(24)
                return redirect(url_for(role))
            except mysql.connector.Error as e: flash(f'Database connection failed (MySQL error {e.errno}). Check your .env and server settings.','error')
        else: flash('Invalid role or password.','error')
    return render_template('login.html')

@app.post('/logout')
def logout():
    session.clear(); return redirect(url_for('login'))

@app.get('/customer')
@require('customer')
def customer():
    products = query('customer','SELECT * FROM vw_public_catalogue ORDER BY product_name')
    term = request.args.get('q','').strip().lower()
    category = request.args.get('category','')
    categories = sorted({p['category_name'] for p in products})
    visible = [p for p in products if term in p['product_name'].lower() and (not category or p['category_name']==category)]
    sort = request.args.get('sort','name')
    if sort == 'low': visible.sort(key=lambda p:p['price'])
    elif sort == 'high': visible.sort(key=lambda p:p['price'], reverse=True)
    elif sort == 'rating': visible.sort(key=lambda p:p['average_rating'], reverse=True)
    wishlist = session.get('wishlist', [])
    if request.args.get('saved') == '1': visible = [p for p in visible if p['product_id'] in wishlist]
    cart_items = query('customer','SELECT * FROM vw_secure_cart ORDER BY product_id')
    orders = query('customer','SELECT * FROM vw_secure_customer_orders ORDER BY order_date DESC')
    return render_template('customer.html', products=visible, orders=orders, categories=categories, term=term, category=category, sort=sort, wishlist=wishlist, saved=request.args.get('saved')=='1', cart_items=cart_items, cart_total=sum(p['subtotal'] for p in cart_items), cart_count=sum(p['quantity'] for p in cart_items))

@app.post('/customer/cart')
@require('customer')
def cart():
    try:
        procedure('customer','secure_add_to_cart',(int(request.form['product_id']),int(request.form['quantity'])))
        flash('Cart quantity saved in MySQL.','success')
    except (ValueError, mysql.connector.Error) as e: flash(getattr(e,'msg','Invalid input.'),'error')
    return redirect(url_for('customer'))

@app.post('/customer/remove')
@require('customer')
def remove_cart():
    try:
        procedure('customer','secure_remove_cart',(int(request.form['product_id']),))
        flash('Item removed from cart.','success')
    except (ValueError,mysql.connector.Error) as e: flash(getattr(e,'msg','Invalid input.'),'error')
    return redirect(url_for('customer')+'#cart')

@app.post('/customer/wishlist')
@require('customer')
def toggle_wishlist():
    try: pid=int(request.form['product_id'])
    except (ValueError,KeyError): abort(400)
    ids=session.get('wishlist',[])
    if pid in ids: ids.remove(pid)
    elif len(ids)<100: ids.append(pid)
    session['wishlist']=ids
    return redirect(url_for('customer')+'#catalogue')

@app.post('/customer/checkout')
@require('customer')
def checkout():
    try:
        rows = procedure('customer','secure_place_order',(int(request.form['address_id']),request.form.get('coupon','').strip() or None,request.form['payment_method']))
        result = rows[0] if rows else {}
        flash(f"Order #{result.get('order_id','')} placed. Payable: ₹{result.get('payable_amount','')}",'success')
    except (ValueError,mysql.connector.Error) as e: flash(getattr(e,'msg','Invalid input.'),'error')
    return redirect(url_for('customer'))

@app.get('/seller')
@require('seller')
def seller():
    return render_template('seller.html', products=query('seller','SELECT * FROM vw_secure_seller_inventory ORDER BY product_id'))

@app.post('/seller/update')
@require('seller')
def update_inventory():
    from decimal import Decimal, InvalidOperation
    try:
        procedure('seller','secure_update_inventory',(int(request.form['product_id']),Decimal(request.form['price']),int(request.form['stock'])))
        flash('Inventory updated successfully.','success')
    except (ValueError,InvalidOperation,mysql.connector.Error) as e: flash(getattr(e,'msg','Invalid input.'),'error')
    return redirect(url_for('seller'))

@app.get('/manager')
@require('manager')
def manager():
    metrics = query('manager','SELECT * FROM vw_manager_dashboard')[0]
    inventory = query('manager','SELECT * FROM vw_seller_inventory ORDER BY stock_quantity')
    return render_template('manager.html', metrics=metrics, inventory=inventory)

@app.errorhandler(mysql.connector.Error)
def db_error(e):
    return render_template('error.html'), 503

if __name__ == '__main__':
    app.run(host='127.0.0.1',port=5000,debug=False)
