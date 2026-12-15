USE SupermarketPOS
GO

-- =========================================
-- Procedure 1: Open a new invoice
-- Invoice number is generated automatically (MAX + 1)
-- The employee must be a cashier in the same branch
-- Returns the new invoice number
-- =========================================
DROP PROCEDURE IF EXISTS sp_create_invoice
GO

CREATE PROCEDURE sp_create_invoice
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
-- Procedure 2: Add a product to an invoice
-- - Takes the current price from products and the branch from the invoice
-- - Rejects zero/negative quantity and quantity larger than stock
-- - If the product is already on the invoice, increases its quantity (upsert)
-- - Stock update and invoice line run in ONE transaction
-- =========================================
DROP PROCEDURE IF EXISTS sp_add_invoice_item
GO

CREATE PROCEDURE sp_add_invoice_item
    @invoice_id   INT,
    @product_code INT,
    @quantity     INT
AS
BEGIN
    SET XACT_ABORT ON

    DECLARE @price_now DECIMAL(10,2)
    SET @price_now = (SELECT saleprice FROM products WHERE product_code = @product_code)

    DECLARE @branch_number INT
    SET @branch_number = (SELECT branch_number FROM invoice WHERE invoice_id = @invoice_id)

    IF @quantity <= 0
        THROW 50005, N'برجاء ادخال قيمه صحيحه', 1

    IF (SELECT quantity FROM stock
        WHERE product_code = @product_code AND branch_number = @branch_number) < @quantity
        THROW 50003, N'هذه الكميه غير متوفره في المخزن', 1

    BEGIN TRY
        BEGIN TRANSACTION

            UPDATE stock
            SET quantity = quantity - @quantity
            WHERE branch_number = @branch_number AND product_code = @product_code

            IF EXISTS (SELECT 1 FROM sold_product
                       WHERE product_code = @product_code AND invoice_id = @invoice_id)
                UPDATE sold_product
                SET quantity = quantity + @quantity
                WHERE product_code = @product_code AND invoice_id = @invoice_id
            ELSE
                INSERT INTO sold_product (invoice_id, product_code, quantity, price)
                VALUES (@invoice_id, @product_code, @quantity, @price_now)

        COMMIT TRANSACTION
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO
-- Test (after creating invoice 21):
-- EXEC sp_add_invoice_item 21, 1001, 2    -- adds milk x2, stock 8 -> 6
-- EXEC sp_add_invoice_item 21, 1001, 2    -- same product again: line becomes x4, stock 4
-- EXEC sp_add_invoice_item 21, 1002, 0    -- error: invalid quantity
-- EXEC sp_add_invoice_item 21, 1015, 50   -- error: not enough stock
