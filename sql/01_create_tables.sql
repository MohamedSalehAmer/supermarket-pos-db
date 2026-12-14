USE master
GO

-- Close any open connections so the database can be dropped
IF DB_ID('SupermarketPOS') IS NOT NULL
    ALTER DATABASE SupermarketPOS SET SINGLE_USER WITH ROLLBACK IMMEDIATE
GO

DROP DATABASE IF EXISTS SupermarketPOS
GO

CREATE DATABASE SupermarketPOS
GO

USE SupermarketPOS
GO
create table branch
(branch_name nvarchar(30) not null ,branch_number int not null constraint pk_branch_branch_number primary key  
,address nvarchar(30) not null , manager_id int)

create table employee
(employee_name nvarchar(20) not null , employee_id int not null constraint pk_employee_employee_id primary key 
,branch_number int not null ,major varchar(20) not null )

create table departement
(departement_name nvarchar(30) not null 
, departement_number int not null constraint pk_departement_departement_number primary key)

create table products
(product_name nvarchar(30) not null ,product_code int not null constraint pk_products_product_code primary key 
,buyprice decimal(10,2) not null constraint ck_product_buyprice check (buyprice>0) 
,saleprice decimal(10,2) not null constraint ck_product_saleprice check (saleprice>0) ,departement_number int not null )

create table stock
(branch_number int not null ,product_code int not null 
,quantity int not null constraint ck_stock_quantity_stock check(quantity >= 0) 
, min_quantity int not null constraint ck_stock_min_quantity check(min_quantity >=0 )
, constraint pk_branch_number_product_code primary key(branch_number,product_code )) 

create table supplier
(supplier_name nvarchar(20) not null ,supplier_id int not null constraint pk_supplier_supplier_id primary key 
,phone varchar(12) )

create table supplied_products
(supplier_id int not null ,product_code int not null
,buyprice decimal(10,2) not null constraint ck_supplied_products_buyprice check (buyprice>0)
,constraint pk_suppliedproducts_supplier_id_product_code primary key(supplier_id,product_code))

create table customer
(customer_id int not null constraint pk_customer_customer_id primary key ,customer_name nvarchar(40) null
,customer_phone varchar(12) constraint uq_customer_phone unique(customer_phone)
,number_of_point int not null constraint df_customer_number_of_point default 0 constraint ck_customer_number_of_point check (number_of_point >= 0))

create table returns
(return_id int not null constraint pk_return_id primary key ,invoice_id int not null 
,product_code int not null , quantity int not null constraint ck_return_quantity_return check(quantity > 0) 
,date_of_return date not null)

create table invoice
(invoice_id int not null  constraint pk_invoice_id primary key 
,branch_number int not null ,type_of_payment varchar(12) not null constraint ck_invoice_type_of_payment check (type_of_payment in ('cash','visa','instapay','smartwallet'))
,discount decimal(10,2) not null constraint ck_invoice_discount check (discount >= 0) constraint df_invoice_discount default 0
,date_of_invoice datetime not null constraint df_invoice_date_of_invoice default getdate() 
,employee_id int not null ,customer_id int)

create table prices
(price_id int not null constraint pk_prices_price_id primary key
,employee_id int not null,product_code int not null 
,new_price decimal(10,2) not null constraint ck_prices_new_Price check(new_price > 0)
,old_price decimal(10,2) not null constraint ck_prices_old_Price check(old_price > 0),date_of_change_price date not null )

create table sold_product
(invoice_id int not null , product_code int not null
,quantity int not null constraint ck_sold_product_quantity check(quantity > 0) 
, price decimal(10,2) not null constraint ck_sold_product_price check (price>0)
,constraint pk_sold_product_invoice_id_product_code primary key(invoice_id,product_code) )



alter table branch
add constraint fk_branch_manager_id
foreign key (manager_id)
references employee(employee_id)

alter table employee
add constraint fk_employee_branch_number
foreign key (branch_number)
references branch(branch_number)

alter table products
add constraint fk_products_departement_number
foreign key (departement_number)
references departement(departement_number)

alter table stock
add constraint fk_stock_branch_number
foreign key (branch_number)
references branch(branch_number)

alter table stock
add constraint fk_stock_product_code
foreign key (product_code)
references products(product_code)

alter table supplied_products
add constraint fk_supplied_products_supplier_id
foreign key (supplier_id)
references supplier(supplier_id)

alter table supplied_products
add constraint fk_supplied_products_product_code
foreign key (product_code)
references products(product_code)

alter table returns
add constraint fk_returns_product_code
foreign key (product_code)
references products(product_code)

alter table returns
add constraint fk_returns_invoice_id
foreign key (invoice_id)
references invoice(invoice_id)

alter table invoice 
add constraint fk_invoice_branch_number
foreign key (branch_number)
references branch(branch_number)

alter table invoice
add constraint fk_invoice_employee_id
foreign key (employee_id)
references employee(employee_id)

alter table invoice
add constraint fk_invoice_customer_id
foreign key (customer_id)
references customer(customer_id)

alter table prices
add constraint fk_prices_employee_id
foreign key (employee_id)
references employee(employee_id)

alter table prices
add constraint fk_prices_product_code
foreign key (product_code)
references products(product_code)


alter table sold_product
add constraint fk_sold_product_invoice_id
foreign key (invoice_id)
references invoice(invoice_id)

alter table sold_product
add constraint fk_sold_product_product_code
foreign key (product_code)
references products(product_code)
GO
