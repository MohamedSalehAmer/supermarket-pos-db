use SupermarketPOS
go
CREATE ROLE role_cashier;
GRANT EXECUTE ON sp_create_invoice TO role_cashier;
grant execute on sp_add_invoice_item to role_cashier;
grant execute on sp_return_invoice_item to role_cashier;
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'login_cashier')
    DROP LOGIN login_cashier;
CREATE LOGIN login_cashier WITH PASSWORD = 'Cashier@2026';   
CREATE USER user_cashier FOR LOGIN login_cashier;            
ALTER ROLE role_cashier ADD MEMBER user_cashier;             
CREATE ROLE role_manager;
GRANT update , execute , select , insert  ON SCHEMA::dbo TO role_manager;
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'login_manager')
    DROP LOGIN login_manager;
CREATE LOGIN login_manager WITH PASSWORD = 'Manager@2026';   
CREATE USER user_manager FOR LOGIN login_manager;           
ALTER ROLE role_manager ADD MEMBER user_manager;            
CREATE ROLE role_storekeeper;
GRANT SELECT ON stock TO role_storekeeper;
GRANT update ON stock TO role_storekeeper;
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'login_storekeeper')
    DROP LOGIN login_storekeeper;
CREATE LOGIN login_storekeeper WITH PASSWORD = 'Storekeeper@2026';   
CREATE USER user_storekeeper FOR LOGIN login_storekeeper;            
ALTER ROLE role_storekeeper ADD MEMBER user_storekeeper;             

