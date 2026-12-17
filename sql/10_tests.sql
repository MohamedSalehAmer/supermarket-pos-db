-- =====================================================
-- 10_tests.sql
-- Run AFTER files 01 -> 09 (in order).
-- Each test has its expected result in the comment.
-- =====================================================
USE SupermarketPOS;
GO

-- =====================================================
-- 1. Security
-- =====================================================

-- ===== الكاشير =====
EXECUTE AS USER = 'user_cashier';
GO
SELECT * FROM stock;                                          -- متوقع: ❌ مرفوض
GO
EXEC sp_create_invoice 1, 102, 'cash';                        -- متوقع: ✅ ينجح
GO
REVERT;
GO

-- ===== أمين المخزن =====
EXECUTE AS USER = 'user_storekeeper';
GO
SELECT * FROM stock;                                          -- متوقع: ✅ ينجح
GO
UPDATE stock SET quantity = 100
WHERE product_code = 1001 AND branch_number = 1;              -- متوقع: ✅ ينجح
GO
UPDATE products SET saleprice = 90 WHERE product_code = 1001; -- متوقع: ❌ مرفوض (الأسعار للمدير بس)
GO
EXEC sp_create_invoice 1, 102, 'cash';                        -- متوقع: ❌ مرفوض (البيع للكاشير والمدير)
GO
REVERT;
GO

-- ===== المدير =====
EXECUTE AS USER = 'user_manager';
GO
SELECT * FROM stock;                                          -- متوقع: ✅ ينجح
GO
UPDATE products SET saleprice = 90 WHERE product_code = 1001; -- متوقع: ✅ ينجح + الـ Trigger يسجّل في prices
GO
DELETE FROM invoice WHERE invoice_id = 1;                     -- متوقع: ❌ مرفوض (الفواتير مبتتمسحش)
GO
SELECT * FROM vw_invoice_details;                             -- متوقع: ✅ ينجح
GO
REVERT;
GO

-- =====================================================
-- 2. Procedures
-- =====================================================

-- ----- sp_create_invoice -----
EXEC sp_create_invoice 1, 102, 'cash';      -- متوقع: ✅ فاتورة جديدة (102 كاشير في فرع 1)
GO
EXEC sp_create_invoice 1, 104, 'cash';      -- متوقع: ❌ 50001 (104 أمين مخزن مش كاشير)
GO
EXEC sp_create_invoice 2, 102, 'cash';      -- متوقع: ❌ 50001 (102 كاشير في فرع 1 مش 2)
GO

-- ----- sp_add_invoice_item -----
EXEC sp_add_invoice_item 1, 1001, 10;       -- متوقع: ✅ إضافة منتج للفاتورة + خصم 10 من المخزون
GO
EXEC sp_add_invoice_item 1, 1001, 12;       -- متوقع: ✅ نفس المنتج: الكمية تزيد 12 (مش صف جديد)
GO
EXEC sp_add_invoice_item 1, 1001, 0;        -- متوقع: ❌ 50005 (الكمية لازم أكبر من صفر)
GO
EXEC sp_add_invoice_item 1, 1001, 999;      -- متوقع: ❌ 50003 (الكمية أكبر من المخزون)
GO

-- ----- sp_return_invoice_item -----
-- تجهيز: فاتورة جديدة بتاريخ النهارده (عشان التست يشتغل في أي يوم)
EXEC sp_create_invoice 1, 102, 'cash';
GO
DECLARE @inv INT = (SELECT MAX(invoice_id) FROM invoice);
EXEC sp_add_invoice_item @inv, 1002, 3;                -- اشترى 3 قطع
GO

DECLARE @inv INT = (SELECT MAX(invoice_id) FROM invoice);
EXEC sp_return_invoice_item @inv, 1002, 1;             -- متوقع: ✅ مرتجع قطعة (فاضل 2 يرجعوا)
GO
DECLARE @inv INT = (SELECT MAX(invoice_id) FROM invoice);
EXEC sp_return_invoice_item @inv, 1002, 0;             -- متوقع: ❌ 50006 (الكمية لازم أكبر من صفر)
GO
DECLARE @inv INT = (SELECT MAX(invoice_id) FROM invoice);
EXEC sp_return_invoice_item @inv, 1003, 1;             -- متوقع: ❌ 50007 (المنتج مش في الفاتورة)
GO
DECLARE @inv INT = (SELECT MAX(invoice_id) FROM invoice);
EXEC sp_return_invoice_item @inv, 1002, 5;             -- متوقع: ❌ 50010 (فاضل 2 بس يرجعوا)
GO
EXEC sp_return_invoice_item 1, 1001, 1;                -- متوقع: ❌ 50009 (فاتورة 25 نوفمبر، عدّى 14 يوم)
GO

-- =====================================================
-- 3. Trigger: trg_change_price
-- =====================================================
UPDATE products SET product_name = product_name WHERE product_code = 1005;  -- متوقع: ❌ مفيش تسجيل (السعر متغيّرش)
GO
UPDATE products SET saleprice = saleprice + 2 WHERE product_code = 1005;   -- متوقع: ✅ صف جديد في prices
GO
UPDATE products SET saleprice = saleprice + 1 WHERE departement_number = 2; -- متوقع: ✅ صف لكل منتج في القسم بأرقام متسلسلة
GO
SELECT * FROM prices ORDER BY price_id;                -- راجع الصفوف الجديدة
GO

-- =====================================================
-- 4. Functions & Views
-- =====================================================
SELECT TOP 10 * FROM vw_invoice_details;               -- متوقع: ✅ تفاصيل الفواتير
GO

-- ملحوظة: اخترنا قيم مش بتتأثر بالتستات اللي فوق (فواتير 4 و13، ومنتجات 1012 و1013 و1019)

-- ----- fn_invoice_id_total -----
SELECT dbo.fn_invoice_id_total(4)  AS invoice_4_total;     -- متوقع: 243.00
SELECT dbo.fn_invoice_id_total(13) AS invoice_13_total;    -- متوقع: 555.00
GO

-- ----- fn_product_stock -----
SELECT dbo.fn_product_stock(2, 1019) AS stock_1019_b2;     -- متوقع: 0
GO

-- ----- fn_customer_total_spent -----
SELECT dbo.fn_customer_total_spent(4) AS customer_4_total; -- متوقع: 0.00 (معملش مشتريات)
SELECT dbo.fn_customer_total_spent(9) AS customer_9_total; -- متوقع: رقم أكبر من صفر
GO

-- ----- fn_product_profit -----
SELECT dbo.fn_product_profit(1013) AS profit_1013;         -- متوقع: 110.00
SELECT dbo.fn_product_profit(1012) AS profit_1012;         -- متوقع: 0.00 (عمره ما اتباع)
GO

-- ----- fn_stock_status -----
SELECT dbo.fn_stock_status(2, 1019) AS status_1019_b2;     -- متوقع: out of stock
SELECT dbo.fn_stock_status(1, 1002) AS status_1002_b1;     -- متوقع: ok
GO
-- نظرة على المخزون كله بعد التستات (هتلاقي فيه low و ok و out of stock)
SELECT branch_number, product_code, quantity, min_quantity,
       dbo.fn_stock_status(branch_number, product_code) AS status
FROM stock
ORDER BY status;
GO
