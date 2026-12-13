USE SupermarketPOS
GO

-- =========================================
-- Function 1: Invoice total after discount
-- (discount is per invoice, so it is subtracted once)
-- =========================================
CREATE OR ALTER FUNCTION fn_invoice_id_total (@invoice_id INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @total_price_after_discount DECIMAL(10,2)

    SET @total_price_after_discount = (SELECT SUM(price * quantity) - discount
                                       FROM invoice i, sold_product sd
                                       WHERE i.invoice_id  = sd.invoice_id
                                         AND sd.invoice_id = @invoice_id
                                       GROUP BY discount)

    RETURN @total_price_after_discount
END
GO
-- Test:
-- SELECT dbo.fn_invoice_id_total(4)    -- 243.00
-- SELECT dbo.fn_invoice_id_total(13)   -- 555.00


-- =========================================
-- Function 2: Current stock quantity of a product in a branch
-- =========================================
CREATE OR ALTER FUNCTION fn_product_stock (@branch_number INT, @product_code INT)
RETURNS INT
AS
BEGIN
    DECLARE @stock_quantity INT

    SET @stock_quantity = (SELECT quantity
                           FROM stock
                           WHERE branch_number = @branch_number
                             AND product_code  = @product_code)

    RETURN @stock_quantity
END
GO
-- Test:
-- SELECT dbo.fn_product_stock(1, 1001)   -- 8
-- SELECT dbo.fn_product_stock(2, 1019)   -- 0


-- =========================================
-- Function 3: Total amount spent by a customer
-- Returns 0 if the customer has no purchases
-- =========================================
CREATE OR ALTER FUNCTION fn_customer_total_spent (@customer_id INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @total DECIMAL(10,2)

    SET @total = (SELECT ISNULL(SUM(quantity * price), 0)
                  FROM customer c, invoice i, sold_product sd
                  WHERE c.customer_id = i.customer_id
                    AND i.invoice_id  = sd.invoice_id
                    AND c.customer_id = @customer_id)

    RETURN @total
END
GO
-- Test:
-- SELECT dbo.fn_customer_total_spent(9)   -- 1070.00
-- SELECT dbo.fn_customer_total_spent(4)   -- 0.00 (no purchases)


-- =========================================
-- Function 4: Total profit of a product
-- (uses the actual sale price stored in sold_product)
-- =========================================
CREATE OR ALTER FUNCTION fn_product_profit (@product_code INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @total_profit DECIMAL(10,2)

    SET @total_profit = (SELECT ISNULL(SUM((sd.price - buyprice) * quantity), 0)
                         FROM products p, sold_product sd
                         WHERE p.product_code  = sd.product_code
                           AND sd.product_code = @product_code)

    RETURN @total_profit
END
GO
-- Test:
-- SELECT dbo.fn_product_profit(1013)   -- 110.00
-- SELECT dbo.fn_product_profit(1012)   -- 0.00 (never sold)


-- =========================================
-- Function 5: Stock status of a product in a branch
-- Returns: 'out of stock' / 'low' / 'ok'
-- =========================================
CREATE OR ALTER FUNCTION fn_stock_status (@branch_number INT, @product_code INT)
RETURNS VARCHAR(20)
AS
BEGIN
    DECLARE @quantity_status VARCHAR(20)

    SET @quantity_status = (SELECT CASE
                                       WHEN quantity = 0             THEN 'out of stock'
                                       WHEN quantity <= min_quantity THEN 'low'
                                       ELSE 'ok'
                                   END
                            FROM stock
                            WHERE branch_number = @branch_number
                              AND product_code  = @product_code)

    RETURN @quantity_status
END
GO
-- Test:
-- SELECT dbo.fn_stock_status(2, 1019)   -- out of stock
-- SELECT dbo.fn_stock_status(1, 1001)   -- low
-- SELECT dbo.fn_stock_status(1, 1002)   -- ok
-- SELECT branch_number, product_code, quantity, min_quantity,
--        dbo.fn_stock_status(branch_number, product_code) AS status
-- FROM stock