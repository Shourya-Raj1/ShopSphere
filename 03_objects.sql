DROP TRIGGER IF EXISTS trg_validate_stock;

DELIMITER $$

CREATE TRIGGER trg_validate_stock
BEFORE UPDATE ON products
FOR EACH ROW
BEGIN
    IF NEW.stock_quantity < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient product stock';
    END IF;
END$$

DELIMITER ;

UPDATE products
SET stock_quantity = -5
WHERE product_id = 3;

DROP TRIGGER IF EXISTS trg_low_stock_alert;

DELIMITER $$

CREATE TRIGGER trg_low_stock_alert
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    IF NEW.stock_quantity < NEW.reorder_level
       AND (
           OLD.stock_quantity >= OLD.reorder_level
           OR NEW.stock_quantity < OLD.stock_quantity
       ) THEN

        IF NOT EXISTS (
            SELECT 1
            FROM low_stock_alerts
            WHERE product_id = NEW.product_id
              AND alert_status = 'Pending'
        ) THEN

            INSERT INTO low_stock_alerts
            (product_id, stock_remaining, alert_status)
            VALUES
            (NEW.product_id, NEW.stock_quantity, 'Pending');

        ELSE

            UPDATE low_stock_alerts
            SET stock_remaining = NEW.stock_quantity
            WHERE product_id = NEW.product_id
              AND alert_status = 'Pending';

        END IF;

    ELSEIF NEW.stock_quantity >= NEW.reorder_level THEN

        UPDATE low_stock_alerts
        SET alert_status = 'Resolved'
        WHERE product_id = NEW.product_id
          AND alert_status = 'Pending';

    END IF;
END$$

DELIMITER ;

START TRANSACTION;

UPDATE products
SET stock_quantity = 3
WHERE product_id = 3;

SELECT * FROM low_stock_alerts;

ROLLBACK;

DROP TRIGGER IF EXISTS trg_product_price_audit;

DELIMITER $$

CREATE TRIGGER trg_product_price_audit
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    IF OLD.price <> NEW.price THEN

        INSERT INTO audit_logs
        (
            table_name,
            record_id,
            action_type,
            old_value,
            new_value,
            changed_by
        )
        VALUES
        (
            'products',
            NEW.product_id,
            'UPDATE',
            CONCAT('Price: ', OLD.price),
            CONCAT('Price: ', NEW.price),
            USER()
        );

    END IF;
END$$

DELIMITER ;

START TRANSACTION;

UPDATE products
SET price = 1800
WHERE product_id = 1;

SELECT * FROM audit_logs;

ROLLBACK;

DROP TRIGGER IF EXISTS trg_review_insert;

DELIMITER $$

CREATE TRIGGER trg_review_insert
AFTER INSERT ON reviews
FOR EACH ROW
BEGIN
    UPDATE products
    SET average_rating = (
        SELECT ROUND(AVG(rating), 2)
        FROM reviews
        WHERE product_id = NEW.product_id
    )
    WHERE product_id = NEW.product_id;
END$$

DELIMITER ;

DROP TRIGGER IF EXISTS trg_review_update;

DELIMITER $$

CREATE TRIGGER trg_review_update
AFTER UPDATE ON reviews
FOR EACH ROW
BEGIN
    UPDATE products
    SET average_rating = (
        SELECT COALESCE(ROUND(AVG(rating), 2), 0)
        FROM reviews
        WHERE product_id = NEW.product_id
    )
    WHERE product_id = NEW.product_id;

    IF OLD.product_id <> NEW.product_id THEN

        UPDATE products
        SET average_rating = (
            SELECT COALESCE(ROUND(AVG(rating), 2), 0)
            FROM reviews
            WHERE product_id = OLD.product_id
        )
        WHERE product_id = OLD.product_id;

    END IF;
END$$

DELIMITER ;

DROP TRIGGER IF EXISTS trg_review_delete;

DELIMITER $$

CREATE TRIGGER trg_review_delete
AFTER DELETE ON reviews
FOR EACH ROW
BEGIN
    UPDATE products
    SET average_rating = (
        SELECT COALESCE(ROUND(AVG(rating), 2), 0)
        FROM reviews
        WHERE product_id = OLD.product_id
    )
    WHERE product_id = OLD.product_id;
END$$

DELIMITER ;

DROP TRIGGER IF EXISTS trg_verified_review;

DELIMITER $$

CREATE TRIGGER trg_verified_review
BEFORE INSERT ON reviews
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM orders o
        JOIN order_items oi
          ON o.order_id = oi.order_id
        WHERE o.customer_id = NEW.customer_id
          AND oi.product_id = NEW.product_id
          AND o.order_status = 'Delivered'
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only verified buyers can review';

    END IF;
END$$

DELIMITER ;

START TRANSACTION;

SELECT product_name, average_rating
FROM products
WHERE product_id = 1;

INSERT INTO reviews
(customer_id, product_id, rating, review_text)
VALUES
(11, 1, 5, 'Excellent sound quality');

SELECT product_name, average_rating
FROM products
WHERE product_id = 1;

UPDATE reviews
SET rating = 3
WHERE customer_id = 11
AND product_id = 1;

SELECT average_rating
FROM products
WHERE product_id = 1;

DELETE FROM reviews
WHERE customer_id = 11
AND product_id = 1;

SELECT average_rating
FROM products
WHERE product_id = 1;
ROLLBACK;

INSERT INTO reviews
(customer_id, product_id, rating, review_text)
VALUES
(1, 30, 5, 'Good product');

SHOW TRIGGERS FROM shopsphere;

DROP PROCEDURE IF EXISTS place_order;

DELIMITER $$

CREATE PROCEDURE place_order(
    IN p_customer_id INT,
    IN p_address_id INT,
    IN p_coupon_code VARCHAR(30),
    IN p_payment_method VARCHAR(20)
)
BEGIN
    DECLARE v_order_id INT;
    DECLARE v_coupon_id INT DEFAULT NULL;
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_price DECIMAL(12,2);
    DECLARE v_stock INT;
    DECLARE v_total DECIMAL(12,2) DEFAULT 0;
    DECLARE v_discount DECIMAL(12,2) DEFAULT 0;
    DECLARE v_item_no INT DEFAULT 0;
    DECLARE v_count INT;
    DECLARE v_done INT DEFAULT 0;

    DECLARE cart_cursor CURSOR FOR
        SELECT product_id, quantity
        FROM cart
        WHERE customer_id = p_customer_id
        ORDER BY product_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_count
    FROM addresses
    WHERE address_id = p_address_id
      AND customer_id = p_customer_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid customer address';
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM cart
    WHERE customer_id = p_customer_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Shopping cart is empty';
    END IF;

    IF p_payment_method IS NULL
       OR p_payment_method NOT IN (
        'UPI', 'Credit Card', 'Debit Card',
        'COD', 'Net Banking'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid payment method';
    END IF;

    INSERT INTO orders
    (
        customer_id,
        address_id,
        total_amount,
        discount_amount,
        order_status
    )
    VALUES
    (
        p_customer_id,
        p_address_id,
        0,
        0,
        'Pending'
    );

    SET v_order_id = LAST_INSERT_ID();

    OPEN cart_cursor;

    cart_loop: LOOP

        FETCH cart_cursor
        INTO v_product_id, v_quantity;

        IF v_done = 1 THEN
            LEAVE cart_loop;
        END IF;

        SELECT price, stock_quantity
        INTO v_price, v_stock
        FROM products
        WHERE product_id = v_product_id
        FOR UPDATE;

        IF v_quantity > v_stock THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient product stock';
        END IF;

        SET v_item_no = v_item_no + 1;

        INSERT INTO order_items
        (
            order_id,
            item_no,
            product_id,
            quantity,
            unit_price
        )
        VALUES
        (
            v_order_id,
            v_item_no,
            v_product_id,
            v_quantity,
            v_price
        );

        UPDATE products
        SET stock_quantity =
            stock_quantity - v_quantity
        WHERE product_id = v_product_id;

        SET v_total =
            v_total + (v_price * v_quantity);

    END LOOP;

    CLOSE cart_cursor;

    SET v_discount =
        calculate_discount(p_coupon_code, v_total);

    IF p_coupon_code IS NOT NULL
       AND p_coupon_code <> '' THEN

        SELECT coupon_id
        INTO v_coupon_id
        FROM coupons
        WHERE coupon_code = p_coupon_code;

    END IF;

    UPDATE orders
    SET total_amount = v_total,
        discount_amount = v_discount,
        coupon_id = v_coupon_id,
        order_status = 'Confirmed'
    WHERE order_id = v_order_id;

    INSERT INTO payments
    (
        order_id,
        payment_method,
        amount,
        payment_status,
        transaction_ref
    )
    VALUES
    (
        v_order_id,
        p_payment_method,
        v_total - v_discount,
        CASE
            WHEN p_payment_method = 'COD'
            THEN 'Pending'
            ELSE 'Success'
        END,
        UUID()
    );

    DELETE FROM cart
    WHERE customer_id = p_customer_id;

    COMMIT;

    SELECT
        v_order_id AS order_id,
        v_total AS total_amount,
        v_discount AS discount_amount,
        v_total - v_discount AS payable_amount,
        'Order placed successfully' AS message;

END$$

DELIMITER ;

SELECT
    c.customer_id,
    p.product_name,
    c.quantity,
    p.price,
    c.quantity * p.price AS subtotal
FROM cart c
JOIN products p
ON c.product_id = p.product_id
WHERE c.customer_id = 1;

DELETE FROM cart
WHERE customer_id = 1;

INSERT INTO cart
(customer_id, product_id, quantity)
VALUES
(1, 3, 2),
(1, 1, 1);

CALL place_order(1, 1, 'SHOP01', 'UPI');

SELECT * FROM orders
ORDER BY order_id DESC
LIMIT 1;

SELECT * FROM order_items
WHERE order_id = (
    SELECT MAX(order_id) FROM orders
);

SELECT * FROM payments
ORDER BY payment_id DESC
LIMIT 1;

SELECT * FROM cart
WHERE customer_id = 1;

SELECT product_name, stock_quantity
FROM products
WHERE product_id IN (1, 3);

SELECT * FROM low_stock_alerts;

INSERT INTO cart
(customer_id, product_id, quantity)
VALUES
(1, 3, 100);

CALL place_order(1, 1, NULL, 'UPI');

SELECT COUNT(*) AS total_orders
FROM orders;

SELECT stock_quantity
FROM products
WHERE product_id = 3;

SELECT * FROM cart
WHERE customer_id = 1;

DELETE FROM cart
WHERE customer_id = 1
AND product_id = 3;

DROP PROCEDURE IF EXISTS process_return;

DELIMITER $$

CREATE PROCEDURE process_return(
    IN p_return_id INT
)
BEGIN
    DECLARE v_order_id INT;
    DECLARE v_item_no INT;
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_purchased INT;
    DECLARE v_returned INT DEFAULT 0;
    DECLARE v_price DECIMAL(12,2);
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_discount DECIMAL(12,2);
    DECLARE v_refund DECIMAL(12,2);
    DECLARE v_paid DECIMAL(12,2);
    DECLARE v_previous_refunds DECIMAL(12,2);
    DECLARE v_return_status VARCHAR(20);
    DECLARE v_order_status VARCHAR(20);
    DECLARE v_payment_status VARCHAR(20);
    DECLARE v_count INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_count
    FROM returns
    WHERE return_id = p_return_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Return request not found';
    END IF;

    SELECT order_id, item_no,
           return_quantity, return_status
    INTO v_order_id, v_item_no,
         v_quantity, v_return_status
    FROM returns
    WHERE return_id = p_return_id
    FOR UPDATE;

    IF v_return_status NOT IN (
        'Requested', 'Approved'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Return already processed or rejected';
    END IF;

    SELECT order_status, total_amount,
           discount_amount
    INTO v_order_status, v_total, v_discount
    FROM orders
    WHERE order_id = v_order_id
    FOR UPDATE;

    IF v_order_status <> 'Delivered' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only delivered orders can be returned';
    END IF;

    SELECT product_id, quantity, unit_price
    INTO v_product_id, v_purchased, v_price
    FROM order_items
    WHERE order_id = v_order_id
      AND item_no = v_item_no
    FOR UPDATE;

    SELECT COALESCE(SUM(return_quantity), 0)
    INTO v_returned
    FROM returns
    WHERE order_id = v_order_id
      AND item_no = v_item_no
      AND return_status = 'Completed';

    IF v_returned + v_quantity > v_purchased THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Return exceeds purchased quantity';
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM payments
    WHERE order_id = v_order_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment record not found';
    END IF;

    SELECT amount, payment_status
    INTO v_paid, v_payment_status
    FROM payments
    WHERE order_id = v_order_id
    FOR UPDATE;

    IF v_payment_status IS NULL
       OR v_payment_status <> 'Success' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Successful payment required';
    END IF;

    SELECT COALESCE(SUM(refund_amount), 0)
    INTO v_previous_refunds
    FROM returns
    WHERE order_id = v_order_id
      AND return_status = 'Completed';

    IF v_total <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid original order amount';
    END IF;

    SET v_refund = ROUND(
        v_quantity * v_price *
        (1 - v_discount / v_total),
        2
    );

    SET v_refund = LEAST(
        v_refund,
        GREATEST(v_paid - v_previous_refunds, 0)
    );

    UPDATE products
    SET stock_quantity =
        stock_quantity + v_quantity
    WHERE product_id = v_product_id;

    UPDATE returns
    SET refund_amount = v_refund,
        return_status = 'Completed'
    WHERE return_id = p_return_id;

    IF v_previous_refunds + v_refund >= v_paid THEN

        UPDATE payments
        SET payment_status = 'Refunded'
        WHERE order_id = v_order_id;

    END IF;

    COMMIT;

    SELECT
        p_return_id AS return_id,
        v_product_id AS product_id,
        v_quantity AS returned_quantity,
        v_refund AS refund_amount,
        'Return processed successfully' AS message;

END$$

DELIMITER ;

SELECT * FROM returns
WHERE return_id = 1;

SELECT product_id, product_name, stock_quantity
FROM products
WHERE product_id = 1;

CALL process_return(1);

SELECT * FROM returns
WHERE return_id = 1;

SELECT product_id, product_name, stock_quantity
FROM products
WHERE product_id = 1;

CALL process_return(1);

CREATE OR REPLACE VIEW vw_customer_orders AS
SELECT
    c.customer_id,
    c.full_name,
    o.order_id,
    o.order_date,
    o.total_amount,
    o.discount_amount,
    o.total_amount - o.discount_amount
        AS payable_amount,
    o.order_status,
    p.payment_method,
    p.payment_status,
    s.tracking_number,
    s.shipment_status
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
LEFT JOIN payments p
    ON o.order_id = p.order_id
LEFT JOIN shipments s
    ON o.order_id = s.order_id;
    
SELECT * FROM vw_customer_orders
WHERE customer_id = 1;

CREATE OR REPLACE VIEW vw_seller_inventory AS
SELECT
    s.seller_id,
    s.seller_name,
    p.product_id,
    p.product_name,
    c.category_name,
    p.price,
    p.stock_quantity,
    p.reorder_level,
    p.average_rating,
    CASE
        WHEN p.stock_quantity = 0
        THEN 'Out of Stock'

        WHEN p.stock_quantity < p.reorder_level
        THEN 'Low Stock'

        ELSE 'Available'
    END AS inventory_status
FROM sellers s
JOIN products p
    ON s.seller_id = p.seller_id
JOIN categories c
    ON p.category_id = c.category_id;
    
SELECT * FROM vw_seller_inventory;

SELECT *
FROM vw_seller_inventory
WHERE inventory_status IN (
    'Low Stock', 'Out of Stock'
);

CREATE OR REPLACE VIEW vw_manager_dashboard AS
SELECT

    (SELECT COUNT(*)
     FROM customers) AS total_customers,

    (SELECT COUNT(*)
     FROM products) AS total_products,

    (SELECT COUNT(*)
     FROM orders) AS total_orders,

    (SELECT COUNT(*)
     FROM orders
     WHERE order_status = 'Delivered')
     AS delivered_orders,

    (SELECT COALESCE(SUM(amount), 0)
     FROM payments
     WHERE payment_status IN (
         'Success', 'Refunded'
     )) AS total_sales_collected,

    (SELECT COALESCE(SUM(refund_amount), 0)
     FROM returns
     WHERE return_status = 'Completed')
     AS total_refunds,

    (
        (SELECT COALESCE(SUM(amount), 0)
         FROM payments
         WHERE payment_status IN (
             'Success', 'Refunded'
         ))
        -
        (SELECT COALESCE(SUM(refund_amount), 0)
         FROM returns
         WHERE return_status = 'Completed')
    ) AS net_sales_collected,

    (SELECT COUNT(*)
     FROM products
     WHERE stock_quantity < reorder_level)
     AS low_stock_products,

    (SELECT COUNT(*)
     FROM returns
     WHERE return_status = 'Requested')
     AS pending_returns;
     
     SELECT * FROM vw_manager_dashboard;
     
     SHOW PROCEDURE STATUS
WHERE Db = 'shopsphere';

SHOW FUNCTION STATUS
WHERE Db = 'shopsphere';

SHOW TRIGGERS FROM shopsphere;

SHOW FULL TABLES FROM shopsphere
WHERE Table_type = 'VIEW';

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