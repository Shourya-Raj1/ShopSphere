# 🛒 ShopSphere

### Full-Stack E-Commerce Order & Inventory Management System

![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-000000?style=for-the-badge&logo=flask&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white)
![CSS3](https://img.shields.io/badge/CSS3-1572B6?style=for-the-badge&logo=css3&logoColor=white)

## 📌 Overview

ShopSphere is a database-driven, full-stack e-commerce
marketplace designed to manage products, customer orders,
inventory, payments, shipments, returns and business analytics.

The project demonstrates how real-world business operations
can be automated using relational database management concepts,
including stored procedures, triggers, functions, transactions
and role-based access control.

Unlike a static e-commerce website, ShopSphere integrates
a functional web interface with a MySQL database, enabling
dynamic product browsing, secure checkout, inventory updates
and business intelligence.

Developed as an industry-oriented DBMS Laboratory Mini Project
(AM593) at Dr. B. C. Roy Engineering College, Durgapur.

---

## 🚀 Project Highlights

| Component | Implementation |
|---|---:|
| Relational Database Tables | 15 |
| Initial Sample Records | 500 |
| Initial Customer Orders | 60 |
| Products | 30 |
| SQL Queries | 20 |
| Business KPI Reports | 5 |
| Database Views | 7 |
| Stored Procedures | 6 |
| SQL Functions | 1 |
| Database Triggers | 7 |
| MySQL Security Roles | 4 |
| Total Database Objects | 36 |

---

## ✨ Features

### Customer Marketplace

- Dynamic product catalogue
- Product search and category filtering
- Price and rating-based sorting
- Shopping cart management
- Wishlist functionality
- Coupon validation and discounts
- Secure checkout
- Simulated payment processing
- Personal order history
- Shipment information

### Seller Dashboard

- Seller-specific inventory management
- Product price updates
- Stock quantity management
- Low-stock monitoring
- Product rating visibility
- Automatic price-change audit logging

### Manager Dashboard

- Revenue and sales monitoring
- Customer and product statistics
- Order performance analysis
- Refund monitoring
- Inventory overview
- Low-stock product identification

### Database Automation

- Automatic order creation
- Real-time inventory deduction
- Low-stock alert generation
- Coupon eligibility validation
- Automatic product rating calculation
- Verified-purchase review validation
- Return and refund processing
- Transaction rollback on failure
- Product price audit trail

---

## 🏗️ System Architecture

```mermaid
flowchart TD
    A[Customer Portal] --> D[Flask Backend]
    B[Seller Portal] --> D
    C[Manager Dashboard] --> D

    D --> E[MySQL Connector]
    E --> F[Role-Based Access Control]

    F --> G[MySQL Database]

    G --> H[Relational Tables]
    G --> I[Stored Procedures]
    G --> J[Triggers and Functions]
    G --> K[Database Views]

    K --> L[Business Analytics]
```

The application follows a three-tier architecture:

1. Presentation Layer — HTML, CSS and Jinja2 templates.
2. Application Layer — Python and Flask.
3. Database Layer — MySQL with automated business logic.

---

## 🛠️ Technology Stack

| Layer | Technology |
|---|---|
| Frontend | HTML5, CSS3 |
| Template Engine | Jinja2 |
| Backend | Python, Flask |
| Database | MySQL 8.x |
| Database Connectivity | MySQL Connector Python |
| Database Design | MySQL Workbench |
| Configuration | Python Dotenv |
| Security | MySQL RBAC and Flask Sessions |
| Version Control | Git and GitHub |
| IDE | Visual Studio Code |

---

## 🗄️ Database Design

The relational database consists of 15 interconnected tables.

| Table | Purpose |
|---|---|
| customers | Customer information |
| addresses | Customer delivery addresses |
| sellers | Seller information |
| categories | Product category hierarchy |
| products | Product catalogue and inventory |
| cart | Shopping cart |
| coupons | Discount rules and validity |
| orders | Customer orders |
| order_items | Individual order line items |
| payments | Simulated payment transactions |
| shipments | Shipping and delivery information |
| returns | Product returns and refunds |
| reviews | Product reviews and ratings |
| low_stock_alerts | Inventory alerts |
| audit_logs | Database change history |

The schema demonstrates relational database design using
primary keys, foreign keys, composite keys, constraints,
referential integrity and normalization principles.

The order_items table uses a composite primary key
and represents a weak entity associated with orders.

---

## ⚙️ Database Automation

### Stored Procedures

| Procedure | Functionality |
|---|---|
| place_order() | Processes customer orders |
| process_return() | Processes returns and refunds |
| secure_place_order() | Restricted customer checkout |
| secure_add_to_cart() | Secure shopping cart update |
| secure_update_inventory() | Seller inventory management |
| secure_remove_cart() | Removes customer cart items |

### SQL Function

- calculate_discount(): Validates coupon eligibility,
  expiry date, minimum order value and discount percentage.

### Triggers

- Negative stock prevention
- Automatic low-stock alerts
- Product price audit logging
- Average rating update after review insertion
- Average rating update after review modification
- Average rating update after review deletion
- Verified-purchase review validation

---

## 🔄 Order Processing Workflow

```mermaid
flowchart TD
    A[Customer Checkout] --> B[Validate Address and Cart]
    B --> C[Validate Product Stock]
    C --> D{Sufficient Stock?}

    D -- No --> E[Reject and Rollback]
    D -- Yes --> F[Create Order and Order Items]

    F --> G[Deduct Inventory]
    G --> H[Check Low Stock]
    H --> I[Validate Coupon and Calculate Discount]
    I --> J[Record Simulated Payment]
    J --> K[Clear Shopping Cart]
    K --> L[Commit Transaction]

    I -- Invalid Coupon --> E
```

Order processing uses database transactions to maintain
atomicity and consistency during checkout.

---

## 📊 Business Analytics

ShopSphere includes 20 meaningful SQL queries covering:

- INNER JOIN, LEFT JOIN and SELF JOIN
- GROUP BY and HAVING
- Nested and correlated subqueries
- CASE expressions
- Date functions
- Common Table Expressions
- RANK and ROW_NUMBER
- Running totals
- LAG window function
- Data consistency validation

### Key Performance Indicators

| KPI | Business Purpose |
|---|---|
| Top 10 Products by Revenue | Identify high-performing products |
| Customer Lifetime Value | Measure historical net customer spending |
| Repeat Purchase Rate | Evaluate customer retention |
| Return Rate by Category | Identify potential quality issues |
| Month-on-Month Sales Growth | Monitor business growth |

---

## 🔐 Database Security

ShopSphere implements Role-Based Access Control (RBAC)
and the Principle of Least Privilege.

| Role | Access |
|---|---|
| Admin | Full ShopSphere database access |
| Customer | Product browsing, own cart and orders |
| Seller | Own product and inventory management |
| Manager | Read-only dashboard and inventory reports |

Security mechanisms include:

- MySQL users and roles
- GRANT and REVOKE operations
- Restricted database views
- Secure wrapper procedures
- Session-based authentication
- Environment-based credential management
- CSRF protection
- SQL parameterization

The current implementation uses fixed demonstration
customer and seller identities.

---

## 📂 Project Structure

```text
ShopSphere/
│
├── 01_schema.sql
├── 02_data.sql
├── 03_objects.sql
├── 04_queries.sql
├── 05_security.sql
├── 06_frontend_upgrade.sql
├── ER_diagram.png
├── README.md
├── .gitignore
│
└── shopsphere_frontend/
    ├── app.py
    ├── requirements.txt
    ├── .env.example
    ├── test_connection.py
    │
    ├── static/
    │   └── style.css
    │
    └── templates/
        ├── base.html
        ├── login.html
        ├── customer.html
        ├── seller.html
        ├── manager.html
        └── error.html
```

---

## 💻 Installation and Setup

### Prerequisites

- Python 3
- MySQL Server 8.x
- MySQL Workbench
- Git
- Visual Studio Code

### 1. Clone the repository

```bash
git clone https://github.com/Shourya-Raj1/ShopSphere.git
cd ShopSphere
```

### 2. Configure the database

Open MySQL Workbench and execute the SQL scripts in order:

```text
01_schema.sql
02_data.sql
03_objects.sql
04_queries.sql
05_security.sql
06_frontend_upgrade.sql
```

Configure your own MySQL user passwords in the security
script before execution.

### 3. Create a virtual environment

```powershell
cd shopsphere_frontend

python -m venv .venv

.\.venv\Scripts\Activate.ps1
```

### 4. Install dependencies

```bash
pip install -r requirements.txt
```

### 5. Configure environment variables

```powershell
Copy-Item .env.example .env
```

Update the `.env` file with your database configuration:

```env
DB_HOST=localhost
DB_PORT=3306

DB_CUSTOMER_PASSWORD=your_customer_password
DB_SELLER_PASSWORD=your_seller_password
DB_MANAGER_PASSWORD=your_manager_password

FLASK_SECRET_KEY=your_generated_secret_key
```

Never commit your actual `.env` file to GitHub.

### 6. Test database connectivity

```bash
python test_connection.py
```

### 7. Run the application

```bash
python app.py
```

Open the application in your browser:

http://127.0.0.1:5000

---

## 🧪 Testing and Validation

The database implementation includes testing scenarios for:

- Successful order placement
- Insufficient inventory
- Invalid and expired coupons
- Transaction rollback
- Automatic low-stock alerts
- Product rating updates
- Duplicate return prevention
- Unauthorized database access
- Order and payment consistency

---

## 🎯 Learning Outcomes

Through this project, I gained practical experience in:

- Relational database design
- SQL programming and query optimization concepts
- Database automation
- Transaction management and ACID properties
- Role-based database security
- Backend development using Flask
- Frontend and database integration
- Business intelligence and KPI analysis
- Git and GitHub version control

---

## 🔮 Future Enhancements

- Dynamic customer registration and authentication
- Individual product details pages
- Real product photographs
- Product recommendation system
- Persistent database-driven wishlist
- Advanced order tracking
- Interactive analytics charts
- Real payment gateway integration
- Admin control panel
- Cloud deployment
- Improved concurrent transaction handling

---

## ⚠️ Disclaimer

ShopSphere is an academic and portfolio project.

All sample customer records and transactions are synthetic.
Payments and refunds are simulated. The application is
designed for local demonstration and is not intended
for production use without additional security,
scalability and payment-processing improvements.

---

## 👨‍💻 Developer

B.Tech — Computer Science and Engineering
(Artificial Intelligence and Machine Learning)

Dr. B. C. Roy Engineering College, Durgapur

[GitHub](https://github.com/Shourya-Raj1)

---

⭐ If you find this project interesting, consider starring
the repository!

**ShopSphere — Transforming relational database concepts
into a functional e-commerce experience.**
