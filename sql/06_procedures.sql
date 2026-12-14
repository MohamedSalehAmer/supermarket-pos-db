USE SupermarketPOS
GO

-- =========================================
-- Procedure 1: Open a new invoice
-- Invoice number is generated automatically (MAX + 1)
-- The employee must be a cashier in the same branch
-- Returns the new invoice number
-- =========================================
CREATE OR ALTER PROCEDURE sp_create_invoice
    @branch_number   INT,
    @employee_id     INT,
    @type_of_payment VARCHAR(20),
    @discount        DECIMAL(10,2) = 0,
    @customer_id     INT = NULL
AS
BEGIN
    DECLARE @new_invoice_id INT
    SET @new_invoice_id = (SELECT ISNULL(MAX(invoice_id), 0) + 1 FROM invoice)

    IF NOT EXISTS (SELECT 1 FROM employee
                   WHERE branch_number = @branch_number
                     AND employee_id   = @employee_id
                     AND major         = 'cashier')
        THROW 50001, N'هذا الموظف ليس كاشير في هذا الفرع', 1

    INSERT INTO invoice (invoice_id, branch_number, employee_id, type_of_payment, discount, customer_id)
    VALUES (@new_invoice_id, @branch_number, @employee_id, @type_of_payment, @discount, @customer_id)

    SELECT @new_invoice_id AS new_invoice_id
END
GO
-- Test:
-- EXEC sp_create_invoice 1, 102, 'visa'   -- returns the new invoice number
-- EXEC sp_create_invoice 1, 104, 'cash'   -- error: not a cashier in this branch


-- =========================================
-- Procedure 2: Add a product to an invoice  (stage 2 - transaction comes next)
-- Takes the current price from products, checks stock, then reduces it
-- =========================================
CREATE OR ALTER PROCEDURE sp_add_invoice_item
    @invoice_id   INT,
    @product_code INT,
    @quantity     INT
AS
BEGIN
    DECLARE @price_now DECIMAL(10,2)
    SET @price_now = (SELECT saleprice FROM products WHERE product_code = @product_code)

    DECLARE @branch_number INT
    SET @branch_number = (SELECT branch_number FROM invoice WHERE invoice_id = @invoice_id)

    IF (SELECT quantity FROM stock
        WHERE branch_number = @branch_number AND product_code = @product_code) < @quantity
        THROW 50002, N'الكميه المطلوبه اكثر من المتاح في المخزن', 1

    UPDATE stock
    SET quantity = quantity - @quantity
    WHERE branch_number = @branch_number AND product_code = @product_code

    INSERT INTO sold_product (invoice_id, product_code, quantity, price)
    VALUES (@invoice_id, @product_code, @quantity, @price_now)
END
GO
-- Test:
-- EXEC sp_add_invoice_item 21, 1001, 2
-- SELECT * FROM stock WHERE branch_number = 1 AND product_code = 1001
