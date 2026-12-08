-- Create database roles

CREATE ROLE IF NOT EXISTS
    'shopsphere_admin',
    'shopsphere_customer',
    'shopsphere_seller',
    'shopsphere_manager';
    
    -- Create demonstration users

CREATE USER IF NOT EXISTS
'shop_admin'@'localhost'
IDENTIFIED BY 'ShopAdmin@001#Demo';

CREATE USER IF NOT EXISTS
'shop_customer'@'localhost'
IDENTIFIED BY 'ShopCustomer@001#Demo';

CREATE USER IF NOT EXISTS
'shop_seller'@'localhost'
IDENTIFIED BY 'ShopSeller@001#Demo';

CREATE USER IF NOT EXISTS
'shop_manager'@'localhost'
IDENTIFIED BY 'ShopManager@001#Demo';

SELECT User, Host
FROM mysql.user
WHERE User LIKE 'shop%';

CREATE OR REPLACE
SQL SECURITY DEFINER
VIEW vw_public_catalogue AS
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.price,
    p.average_rating,
    CASE
        WHEN p.stock_quantity > 0
        THEN 'Available'
        ELSE 'Out of Stock'
    END AS availability
FROM products p
JOIN categories c
    ON p.category_id = c.category_id;
    
    SELECT * FROM vw_public_catalogue;
    
   CREATE OR REPLACE
SQL SECURITY DEFINER
VIEW vw_secure_customer_orders AS
SELECT *
FROM vw_customer_orders
WHERE customer_id = 1; 

SELECT * FROM vw_secure_customer_orders;

CREATE OR REPLACE
SQL SECURITY DEFINER
VIEW vw_secure_seller_inventory AS
SELECT *
FROM vw_seller_inventory
WHERE seller_id = 1;

SELECT * FROM vw_secure_seller_inventory;

DROP PROCEDURE IF EXISTS secure_place_order;

DELIMITER $$

CREATE PROCEDURE secure_place_order(
    IN p_address_id INT,
    IN p_coupon_code VARCHAR(30),
    IN p_payment_method VARCHAR(20)
)
SQL SECURITY DEFINER
BEGIN

    CALL place_order(
        1,
        p_address_id,
        p_coupon_code,
        p_payment_method
    );

END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS secure_add_to_cart;

DELIMITER $$

CREATE PROCEDURE secure_add_to_cart(
    IN p_product_id INT,
    IN p_quantity INT
)
SQL SECURITY DEFINER
BEGIN

    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid quantity';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM products
        WHERE product_id = p_product_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product not found';
    END IF;

    INSERT INTO cart
        (customer_id, product_id, quantity)
    VALUES
        (1, p_product_id, p_quantity)
    ON DUPLICATE KEY UPDATE
        quantity = p_quantity;

END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS secure_update_inventory;

DELIMITER $$

CREATE PROCEDURE secure_update_inventory(
    IN p_product_id INT,
    IN p_price DECIMAL(12,2),
    IN p_stock INT
)
SQL SECURITY DEFINER
BEGIN

    IF p_price IS NULL OR p_price <= 0
       OR p_stock IS NULL OR p_stock < 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid price or stock';

    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM products
        WHERE product_id = p_product_id
          AND seller_id = 1
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Access denied: Product not owned by seller';

    END IF;

    UPDATE products
    SET price = p_price,
        stock_quantity = p_stock
    WHERE product_id = p_product_id
      AND seller_id = 1;

END$$

DELIMITER ;

GRANT ALL PRIVILEGES
ON shopsphere.*
TO 'shopsphere_admin';

GRANT SELECT
ON shopsphere.vw_public_catalogue
TO 'shopsphere_customer';

GRANT SELECT
ON shopsphere.vw_secure_customer_orders
TO 'shopsphere_customer';

GRANT EXECUTE
ON PROCEDURE shopsphere.secure_add_to_cart
TO 'shopsphere_customer';

GRANT EXECUTE
ON PROCEDURE shopsphere.secure_place_order
TO 'shopsphere_customer';

GRANT SELECT
ON shopsphere.vw_public_catalogue
TO 'shopsphere_seller';

GRANT SELECT
ON shopsphere.vw_secure_seller_inventory
TO 'shopsphere_seller';

GRANT EXECUTE
ON PROCEDURE shopsphere.secure_update_inventory
TO 'shopsphere_seller';

GRANT SELECT
ON shopsphere.vw_manager_dashboard
TO 'shopsphere_manager';

GRANT SELECT
ON shopsphere.vw_seller_inventory
TO 'shopsphere_manager';

GRANT 'shopsphere_admin'
TO 'shop_admin'@'localhost';

GRANT 'shopsphere_customer'
TO 'shop_customer'@'localhost';

GRANT 'shopsphere_seller'
TO 'shop_seller'@'localhost';

GRANT 'shopsphere_manager'
TO 'shop_manager'@'localhost';

SET DEFAULT ROLE 'shopsphere_admin'
TO 'shop_admin'@'localhost';

SET DEFAULT ROLE 'shopsphere_customer'
TO 'shop_customer'@'localhost';

SET DEFAULT ROLE 'shopsphere_seller'
TO 'shop_seller'@'localhost';

SET DEFAULT ROLE 'shopsphere_manager'
TO 'shop_manager'@'localhost';

GRANT UPDATE
ON shopsphere.products
TO 'shopsphere_manager';

SHOW GRANTS FOR 'shopsphere_manager';

REVOKE UPDATE
ON shopsphere.products
FROM 'shopsphere_manager';

SHOW GRANTS FOR 'shopsphere_manager';

SELECT USER(), CURRENT_ROLE();

SELECT * FROM shopsphere.vw_public_catalogue;

SELECT *
FROM shopsphere.vw_secure_customer_orders;

SELECT * FROM shopsphere.customers;

UPDATE shopsphere.products
SET price = 1
WHERE product_id = 1;

SELECT USER(), CURRENT_ROLE();

SELECT *
FROM shopsphere.vw_secure_seller_inventory;

START TRANSACTION;

CALL shopsphere.secure_update_inventory(
    1, 1600, 90
);

SELECT *
FROM shopsphere.vw_secure_seller_inventory;

ROLLBACK;

CALL shopsphere.secure_update_inventory(
    2, 1000, 50
);

SELECT * FROM shopsphere.payments;

SELECT *
FROM shopsphere.vw_manager_dashboard;

SELECT *
FROM shopsphere.vw_seller_inventory;

UPDATE shopsphere.products
SET price = 100
WHERE product_id = 1;

SHOW GRANTS FOR 'shop_admin'@'localhost'
USING 'shopsphere_admin';

SHOW GRANTS FOR 'shop_customer'@'localhost'
USING 'shopsphere_customer';

SHOW GRANTS FOR 'shop_seller'@'localhost'
USING 'shopsphere_seller';

SHOW GRANTS FOR 'shop_manager'@'localhost'
USING 'shopsphere_manager';

SELECT 'Tables' AS object_type, COUNT(*) AS total
FROM information_schema.tables
WHERE table_schema = 'shopsphere'
AND table_type = 'BASE TABLE'

UNION ALL

SELECT 'Views', COUNT(*)
FROM information_schema.views
WHERE table_schema = 'shopsphere'

UNION ALL

SELECT 'Procedures', COUNT(*)
FROM information_schema.routines
WHERE routine_schema = 'shopsphere'
AND routine_type = 'PROCEDURE'

UNION ALL

SELECT 'Functions', COUNT(*)
FROM information_schema.routines
WHERE routine_schema = 'shopsphere'
AND routine_type = 'FUNCTION'

UNION ALL

SELECT 'Triggers', COUNT(*)
FROM information_schema.triggers
WHERE trigger_schema = 'shopsphere';