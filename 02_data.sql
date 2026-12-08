USE shopsphere;

START TRANSACTION;

INSERT INTO customers
(customer_id, full_name, email, phone)
VALUES
(1,'Rahul Sharma','rahul@example.com','9000000001'),
(2,'Priya Singh','priya@example.com','9000000002'),
(3,'Amit Kumar','amit@example.com','9000000003'),
(4,'Sneha Das','sneha@example.com','9000000004'),
(5,'Rohan Gupta','rohan@example.com','9000000005'),
(6,'Ananya Roy','ananya@example.com','9000000006'),
(7,'Vikram Patel','vikram@example.com','9000000007'),
(8,'Neha Verma','neha@example.com','9000000008'),
(9,'Arjun Mehta','arjun@example.com','9000000009'),
(10,'Riya Sen','riya@example.com','9000000010'),
(11,'Aditya Mishra','aditya@example.com','9000000011'),
(12,'Pooja Yadav','pooja@example.com','9000000012'),
(13,'Karan Shah','karan@example.com','9000000013'),
(14,'Ishita Bose','ishita@example.com','9000000014'),
(15,'Sourav Dutta','sourav@example.com','9000000015'),
(16,'Kavya Nair','kavya@example.com','9000000016'),
(17,'Manish Jain','manish@example.com','9000000017'),
(18,'Simran Kaur','simran@example.com','9000000018'),
(19,'Akash Sinha','akash@example.com','9000000019'),
(20,'Diya Ghosh','diya@example.com','9000000020');

SELECT * FROM customers;

INSERT INTO addresses
(address_id, customer_id, address_line,
city, state, pincode, address_type)
VALUES
(1,1,'12 Park Road','Kolkata','West Bengal','700016','Home'),
(2,2,'45 MG Road','Delhi','Delhi','110001','Home'),
(3,3,'21 Station Road','Patna','Bihar','800001','Home'),
(4,4,'18 City Centre','Durgapur','West Bengal','713216','Home'),
(5,5,'32 Lake Road','Mumbai','Maharashtra','400001','Home'),
(6,6,'11 College Road','Kolkata','West Bengal','700073','Home'),
(7,7,'56 Market Road','Ahmedabad','Gujarat','380001','Home'),
(8,8,'24 Civil Lines','Lucknow','Uttar Pradesh','226001','Home'),
(9,9,'17 Residency Road','Bengaluru','Karnataka','560025','Home'),
(10,10,'32 GT Road','Asansol','West Bengal','713301','Home'),
(11,11,'28 Boring Road','Patna','Bihar','800001','Home'),
(12,12,'14 Sector Road','Noida','Uttar Pradesh','201301','Home'),
(13,13,'41 Ring Road','Surat','Gujarat','395002','Home'),
(14,14,'25 Salt Lake','Kolkata','West Bengal','700091','Home'),
(15,15,'10 Benachity','Durgapur','West Bengal','713213','Home'),
(16,16,'33 Marine Road','Kochi','Kerala','682031','Home'),
(17,17,'27 MI Road','Jaipur','Rajasthan','302001','Home'),
(18,18,'19 Mall Road','Amritsar','Punjab','143001','Home'),
(19,19,'15 Main Road','Ranchi','Jharkhand','834001','Home'),
(20,20,'22 College Street','Kolkata','West Bengal','700073','Home'),
(21,1,'15 Business Park','Kolkata','West Bengal','700091','Office'),
(22,2,'22 Corporate Tower','Delhi','Delhi','110019','Office'),
(23,4,'10 Industrial Area','Durgapur','West Bengal','713201','Office'),
(24,9,'35 Tech Park','Bengaluru','Karnataka','560066','Office'),
(25,15,'18 City Centre','Durgapur','West Bengal','713216','Office');

INSERT INTO sellers
(seller_id, seller_name, email, phone, city)
VALUES
(1,'TechZone','techzone@example.com','8000000001','Kolkata'),
(2,'Digital Hub','digitalhub@example.com','8000000002','Delhi'),
(3,'Fashion Street','fashion@example.com','8000000003','Mumbai'),
(4,'Urban Footwear','urban@example.com','8000000004','Agra'),
(5,'Home Essentials','home@example.com','8000000005','Pune'),
(6,'Book World','books@example.com','8000000006','Kolkata'),
(7,'Fitness Store','fitness@example.com','8000000007','Delhi'),
(8,'Smart Gadgets','gadgets@example.com','8000000008','Bengaluru'),
(9,'Beauty Corner','beauty@example.com','8000000009','Mumbai'),
(10,'Kitchen House','kitchen@example.com','8000000010','Chennai'),
(11,'Office Point','office@example.com','8000000011','Noida'),
(12,'Travel Gear','travel@example.com','8000000012','Jaipur'),
(13,'Gaming Zone','gaming@example.com','8000000013','Bengaluru'),
(14,'Mobile Planet','mobile@example.com','8000000014','Delhi'),
(15,'Style Avenue','style@example.com','8000000015','Surat'),
(16,'Sports Arena','sports@example.com','8000000016','Jalandhar'),
(17,'Decor Studio','decor@example.com','8000000017','Kolkata'),
(18,'Toy Kingdom','toys@example.com','8000000018','Mumbai'),
(19,'Personal Care Hub','care@example.com','8000000019','Pune'),
(20,'Daily Needs','daily@example.com','8000000020','Durgapur');

INSERT INTO categories
(category_id, category_name, description, parent_category_id)
VALUES
(1,'Electronics','Electronic devices',NULL),
(2,'Fashion','Clothing and fashion',NULL),
(3,'Home and Kitchen','Household products',NULL),
(4,'Books','Educational and general books',NULL),
(5,'Sports','Sports and fitness products',NULL),
(6,'Beauty','Beauty products',NULL),
(7,'Toys','Toys and games',NULL),
(8,'Grocery','Daily essentials',NULL),
(9,'Office Supplies','Office products',NULL),
(10,'Travel','Travel accessories',NULL);

INSERT INTO categories
(category_id, category_name, description, parent_category_id)
VALUES
(11,'Mobile Phones','Smartphones',1),
(12,'Laptops','Portable computers',1),
(13,'Audio','Headphones and speakers',1),
(14,'Computer Accessories','Keyboard and mouse',1),
(15,'Mens Clothing','Clothing for men',2),
(16,'Womens Clothing','Clothing for women',2),
(17,'Footwear','Shoes and sandals',2),
(18,'Kitchen Appliances','Kitchen electronics',3),
(19,'Fitness Equipment','Workout accessories',5),
(20,'Personal Care','Personal care products',6);

INSERT INTO products
(product_id, seller_id, category_id, product_name,
price, stock_quantity, reorder_level)
VALUES
(1,1,13,'Wireless Headphones',1500,100,5),
(2,2,14,'Mechanical Keyboard',2500,100,5),
(3,2,14,'Wireless Mouse',699,100,5),
(4,14,11,'Android Smartphone',15999,100,5),
(5,1,12,'Business Laptop',45999,100,5),
(6,8,13,'Bluetooth Speaker',1999,100,5),
(7,3,15,'Cotton T-Shirt',599,100,5),
(8,15,16,'Casual Kurti',899,100,5),
(9,4,17,'Running Shoes',1999,100,5),
(10,4,17,'Casual Sneakers',1499,100,5),
(11,5,3,'Bedsheet Set',799,100,5),
(12,10,18,'Electric Kettle',1299,100,5),
(13,10,18,'Mixer Grinder',2999,100,5),
(14,6,4,'DBMS Textbook',650,100,5),
(15,6,4,'Python Programming Book',799,100,5),
(16,7,19,'Dumbbell Set',1499,100,5),
(17,16,5,'Cricket Bat',1899,100,5),
(18,7,19,'Yoga Mat',499,100,5),
(19,9,6,'Vitamin C Face Serum',599,100,5),
(20,19,20,'Hair Shampoo',349,100,5),
(21,11,9,'Notebook Set',299,100,5),
(22,11,9,'Desk Organizer',599,100,5),
(23,12,10,'Travel Backpack',1799,100,5),
(24,12,10,'Travel Suitcase',3499,100,5),
(25,13,14,'Gaming Mouse',1299,100,5),
(26,13,13,'Gaming Headset',2299,100,5),
(27,17,3,'LED Table Lamp',899,100,5),
(28,18,7,'Remote Control Car',999,100,5),
(29,20,8,'Premium Rice 5kg',499,100,5),
(30,20,8,'Cooking Oil 1L',159,100,5);

SELECT product_id, product_name, price, stock_quantity
FROM products;

CREATE TEMPORARY TABLE temp_numbers AS
SELECT ones.n + tens.n * 10 + 1 AS n
FROM
(
    SELECT 0 AS n UNION ALL SELECT 1
    UNION ALL SELECT 2 UNION ALL SELECT 3
    UNION ALL SELECT 4 UNION ALL SELECT 5
    UNION ALL SELECT 6 UNION ALL SELECT 7
    UNION ALL SELECT 8 UNION ALL SELECT 9
) ones
CROSS JOIN
(
    SELECT 0 AS n UNION ALL SELECT 1
    UNION ALL SELECT 2 UNION ALL SELECT 3
    UNION ALL SELECT 4 UNION ALL SELECT 5
) tens;

SELECT * FROM temp_numbers ORDER BY n;

INSERT INTO coupons
(coupon_id, coupon_code, discount_percent,
minimum_order_value, valid_from, expiry_date, is_active)
SELECT
    n,
    CONCAT('SHOP', LPAD(n, 2, '0')),
    CASE MOD(n, 4)
        WHEN 0 THEN 5
        WHEN 1 THEN 10
        WHEN 2 THEN 15
        ELSE 20
    END,
    500,
    '2026-09-01',
    CASE
        WHEN n <= 15 THEN '2026-12-31'
        ELSE '2026-10-31'
    END,
    CASE WHEN n = 15 THEN FALSE ELSE TRUE END
FROM temp_numbers
WHERE n <= 20;

INSERT INTO cart
(customer_id, product_id, quantity)
SELECT
    n,
    MOD(n * 3, 30) + 1,
    MOD(n, 3) + 1
FROM temp_numbers
WHERE n <= 20;

SELECT * FROM cart;

INSERT INTO orders
(order_id, customer_id, address_id,
order_date, total_amount, discount_amount, order_status)
SELECT
    n,
    MOD(n - 1, 20) + 1,
    MOD(n - 1, 20) + 1,
    DATE_ADD('2026-09-01', INTERVAL n DAY),
    0,
    0,
    CASE
        WHEN n <= 40 THEN 'Delivered'
        WHEN n <= 50 THEN 'Shipped'
        ELSE 'Confirmed'
    END
FROM temp_numbers;


UPDATE orders
SET order_date = DATE_ADD(
    '2026-09-01',
    INTERVAL (order_id - 1) DAY
)
WHERE order_id BETWEEN 1 AND 20;

UPDATE orders
SET order_date = DATE_ADD(
    '2026-10-01',
    INTERVAL (order_id - 21) DAY
)
WHERE order_id BETWEEN 21 AND 40;

UPDATE orders
SET order_date = DATE_ADD(
    '2026-11-01',
    INTERVAL (order_id - 41) DAY
)
WHERE order_id BETWEEN 41 AND 60;

INSERT INTO order_items
(order_id, item_no, product_id, quantity, unit_price)
SELECT
    o.order_id,
    1,
    p.product_id,
    MOD(o.order_id, 3) + 1,
    p.price
FROM orders o
JOIN products p
ON p.product_id = MOD(o.order_id - 1, 30) + 1;

INSERT INTO order_items
(order_id, item_no, product_id, quantity, unit_price)
SELECT
    o.order_id,
    2,
    p.product_id,
    MOD(o.order_id, 2) + 1,
    p.price
FROM orders o
JOIN products p
ON p.product_id = MOD(o.order_id + 9, 30) + 1;

SELECT * FROM order_items;

SELECT COUNT(*) AS total_order_items
FROM order_items;

UPDATE orders o
JOIN
(
    SELECT order_id, SUM(subtotal) AS order_total
    FROM order_items
    GROUP BY order_id
) oi
ON o.order_id = oi.order_id
SET o.total_amount = oi.order_total;

UPDATE orders
SET coupon_id = 1,
    discount_amount = ROUND(total_amount * 0.10, 2)
WHERE order_id BETWEEN 51 AND 60
AND total_amount >= 500;

SELECT
    order_id,
    total_amount,
    discount_amount,
    total_amount - discount_amount AS final_amount
FROM orders;

INSERT INTO payments
(order_id, payment_method, amount,
payment_status, transaction_ref, payment_date)
SELECT
    order_id,
    CASE MOD(order_id, 5)
        WHEN 0 THEN 'UPI'
        WHEN 1 THEN 'Credit Card'
        WHEN 2 THEN 'Debit Card'
        WHEN 3 THEN 'Net Banking'
        ELSE 'UPI'
    END,
    total_amount - discount_amount,
    'Success',
    CONCAT('TXN2026', LPAD(order_id, 5, '0')),
    order_date
FROM orders;

INSERT INTO shipments
(order_id, courier_name, tracking_number,
shipped_date, delivery_date, shipment_status)
SELECT
    order_id,
    CASE MOD(order_id, 3)
        WHEN 0 THEN 'Delhivery'
        WHEN 1 THEN 'Blue Dart'
        ELSE 'DTDC'
    END,
    CONCAT('TRACK', LPAD(order_id, 6, '0')),
    DATE_ADD(order_date, INTERVAL 1 DAY),
    CASE
        WHEN order_status = 'Delivered'
        THEN DATE_ADD(order_date, INTERVAL 4 DAY)
        ELSE NULL
    END,
    CASE
        WHEN order_status = 'Delivered' THEN 'Delivered'
        ELSE 'Shipped'
    END
FROM orders
WHERE order_status IN ('Delivered', 'Shipped');

INSERT INTO returns
(order_id, item_no, return_quantity,
return_reason, return_date, refund_amount, return_status)
SELECT
    oi.order_id,
    oi.item_no,
    1,
    CASE MOD(oi.order_id, 5)
        WHEN 0 THEN 'Damaged product'
        WHEN 1 THEN 'Wrong product received'
        WHEN 2 THEN 'Quality issue'
        WHEN 3 THEN 'Size mismatch'
        ELSE 'Product not as described'
    END,
    DATE_ADD(o.order_date, INTERVAL 6 DAY),
    0,
    'Requested'
FROM order_items oi
JOIN orders o
ON oi.order_id = o.order_id
WHERE oi.order_id BETWEEN 1 AND 15
AND oi.item_no = 1
AND o.order_status = 'Delivered';

INSERT INTO reviews
(customer_id, product_id, rating,
review_text, review_date)
SELECT
    o.customer_id,
    oi.product_id,
    CASE MOD(o.order_id + oi.item_no, 5)
        WHEN 0 THEN 2
        WHEN 1 THEN 3
        WHEN 2 THEN 4
        ELSE 5
    END,
    CASE MOD(o.order_id + oi.item_no, 5)
        WHEN 0 THEN 'Product quality could be better'
        WHEN 1 THEN 'Average experience'
        WHEN 2 THEN 'Good product'
        ELSE 'Excellent product'
    END,
    DATE_ADD(o.order_date, INTERVAL 5 DAY)
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
WHERE o.order_id BETWEEN 1 AND 20;

UPDATE products p
JOIN
(
    SELECT product_id, AVG(rating) AS avg_rating
    FROM reviews
    GROUP BY product_id
) r
ON p.product_id = r.product_id
SET p.average_rating = ROUND(r.avg_rating, 2);

SELECT product_name, average_rating
FROM products
ORDER BY average_rating DESC;


UPDATE products p
JOIN
(
    SELECT product_id, SUM(quantity) AS sold_quantity
    FROM order_items
    GROUP BY product_id
) oi
ON p.product_id = oi.product_id
SET p.stock_quantity =
    p.stock_quantity - oi.sold_quantity;
    
UPDATE products
SET stock_quantity = 5
WHERE product_id IN (3, 18, 29);

DROP TEMPORARY TABLE temp_numbers;

COMMIT;

SELECT 'customers' AS table_name, COUNT(*) AS total_rows
FROM customers
UNION ALL
SELECT 'addresses', COUNT(*) FROM addresses
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'categories', COUNT(*) FROM categories
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'cart', COUNT(*) FROM cart
UNION ALL
SELECT 'coupons', COUNT(*) FROM coupons
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'shipments', COUNT(*) FROM shipments
UNION ALL
SELECT 'returns', COUNT(*) FROM returns
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL
SELECT 'low_stock_alerts', COUNT(*) FROM low_stock_alerts
UNION ALL
SELECT 'audit_logs', COUNT(*) FROM audit_logs;

SELECT
    o.order_id,
    c.full_name,
    o.order_date,
    o.total_amount,
    o.discount_amount,
    p.amount AS paid_amount,
    p.payment_method,
    o.order_status
FROM orders o
JOIN customers c
ON o.customer_id = c.customer_id
JOIN payments p
ON o.order_id = p.order_id
ORDER BY o.order_id
LIMIT 10;

SELECT
    o.order_id,
    o.total_amount - o.discount_amount AS payable,
    p.amount AS paid
FROM orders o
JOIN payments p
ON o.order_id = p.order_id
WHERE o.total_amount - o.discount_amount <> p.amount;