USE SupermarketPOS
GO

-- =========================================
-- View: invoice details (one row per invoice line)
-- =========================================
CREATE OR ALTER VIEW vw_invoice_details
AS
SELECT i.invoice_id, date_of_invoice, branch_name,
       employee_name, ISNULL(customer_name, N'عميل غير مسجل') AS customer_name,
       product_name, quantity, price, (quantity * price) AS total
FROM invoice i
INNER JOIN sold_product sp ON i.invoice_id    = sp.invoice_id
LEFT  JOIN customer c      ON c.customer_id   = i.customer_id
INNER JOIN branch b        ON b.branch_number = i.branch_number
INNER JOIN products p      ON p.product_code  = sp.product_code
INNER JOIN employee e      ON e.employee_id   = i.employee_id
GO
