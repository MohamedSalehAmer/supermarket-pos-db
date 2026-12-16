use SupermarketPOS 
go
EXECUTE AS USER = 'user_cashier';
GO
SELECT * FROM stock;                     -- متوقع: ❌ مرفوض
GO
EXEC sp_create_invoice 1, 102, 'cash';   -- متوقع: ✅ ينجح
GO
REVERT;


-- ===== أمين المخزن =====
EXECUTE AS USER = 'user_storekeeper';
GO
SELECT * FROM stock;                                          -- متوقع: ✅ ينجح
GO
UPDATE stock SET quantity = 10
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