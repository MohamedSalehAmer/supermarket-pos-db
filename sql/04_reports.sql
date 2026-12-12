USE SupermarketPOS
GO

-- 
-- Report 1: Total sales per branch
SELECT branch_name, SUM(total) AS total_sales
FROM vw_invoice_details
GROUP BY branch_name;

-- 
-- Report 2: Top 5 best-selling products (by quantity)
-- 
SELECT TOP 5 product_name, SUM(quantity) AS total_quantity
FROM vw_invoice_details
GROUP BY product_name
ORDER BY total_quantity DESC;

-- Report 3: Best-selling product in each department
-- 
WITH vip_product AS (
    SELECT departement_name, product_name, SUM(quantity) AS total_quantity,
           ROW_NUMBER() OVER (PARTITION BY departement_name ORDER BY SUM(quantity) DESC) AS rn
    FROM products p, departement d, sold_product s
    WHERE p.departement_number = d.departement_number
      AND p.product_code = s.product_code
    GROUP BY departement_name, product_name
)
SELECT * FROM vip_product
WHERE rn = 1
ORDER BY total_quantity DESC;