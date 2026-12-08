USE shopsphere;

CREATE OR REPLACE SQL SECURITY DEFINER
VIEW vw_secure_cart AS
SELECT
    c.product_id,
    p.product_name,
    p.price,
    c.quantity,
    p.stock_quantity,
    p.price * c.quantity AS subtotal
FROM cart c
JOIN products p
    ON p.product_id = c.product_id
WHERE c.customer_id = 1;

GRANT SELECT
ON shopsphere.vw_secure_cart
TO 'shopsphere_customer';

DROP PROCEDURE IF EXISTS secure_remove_cart;

DELIMITER $$

CREATE PROCEDURE secure_remove_cart(
    IN p_product_id INT
)
SQL SECURITY DEFINER
BEGIN
    DELETE FROM cart
    WHERE customer_id = 1
    AND product_id = p_product_id;
END$$

DELIMITER ;

GRANT EXECUTE
ON PROCEDURE shopsphere.secure_remove_cart
TO 'shopsphere_customer';