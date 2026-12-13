USE master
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



INSERT INTO departement (departement_number, departement_name)
VALUES (1, N'ألبان'),
       (2, N'مشروبات'),
       (3, N'منظفات'),
       (4, N'مخبوزات'),
       (5, N'معلبات')

insert into supplier (supplier_id , supplier_name ,phone)
values (1,N'جهينه','01001234567'),
       (2,N'بيبسكو','01112345678'),
       (3,N'المتحده للتوزيع','01223456789')

insert into customer(customer_id,customer_name,customer_phone,number_of_point)
values (1,N'مصطفي عبدالله','01012345678',120),
              (2,N'نورهان احمد','01123456789',450),
              (3,N'حسام الدين علي','01234567890',30),
              (4,N'دينا محمود','01512345678',0),
              (5,N'اسلام رضا','01098765432',980),
              (6,N'مريم فاروق','01187654321',75),
              (7,N'طارق سعيد','01276543210',210),
              (8,N'رنا يوسف','01565432109',15),
              (9,N'شريف ممدوح','01054321098',600),
              (10,N'اسمان صلاح','01143210987',0)

insert into branch(branch_number , branch_name , address , manager_id)
values (1,N'سموحه',N'شارع فوزي معاذ',null),
       (2,N'المنشيه',N'ميدان المنشيه',null)

insert into employee (employee_id , employee_name , branch_number , major)
values (101,N'احمد علي',1,'manager'),
       (102,N'محمود حسن',1,'cashier'),
       (103,N'ساره ابراهيم',1,'cashier'),
       (104,N'كريم عادل',1,'storekeeper'),
       (105,N'مني سمير',2,'manager'),
       (106,N'ياسر فتحي',2,'cashier'),
       (107,N'هيه مصطفي',2,'cashier'),
       (108,N'عمر خالد',2,'storekeeper')
update branch
set manager_id = 101
where branch_number = 1
update branch
set manager_id = 105
where branch_number = 2

INSERT INTO products (product_code, product_name, buyprice, saleprice, departement_number)
VALUES
(1001, N'لبن جهينة 1 لتر',        30.00,  36.00, 1),
(1002, N'زبادي جهينة',             6.00,   8.00, 1),
(1003, N'جبنة دومتي 500 جم',       38.00,  45.00, 1),
(1004, N'زبدة لورباك 200 جم',      85.00,  99.00, 1),
(1005, N'لبن رايب',                14.00,  17.50, 1),
(1006, N'جبنة رومي 250 جم',        70.00,  84.00, 1),
(1007, N'بيبسي 1 لتر',             18.00,  22.00, 2),
(1008, N'سفن أب 1 لتر',            18.00,  22.00, 2),
(1009, N'مياه نستله 1.5 لتر',       6.50,   8.00, 2),
(1010, N'عصير جهينة مانجو',        12.00,  15.00, 2),
(1011, N'شاي العروسة 250 جم',      55.00,  65.00, 2),
(1012, N'نسكافيه كلاسيك 50 جم',    75.00,  90.00, 2),
(1013, N'أريال 2.5 كجم',          210.00, 245.00, 3),
(1014, N'برسيل جل 1 لتر',          95.00, 115.00, 3),
(1015, N'فيري 650 مل',             40.00,  49.00, 3),
(1016, N'كلوركس 1 لتر',            22.00,  27.00, 3),
(1017, N'صابون لوكس',              12.00,  15.00, 3),
(1018, N'مناديل فاين',             25.00,  30.00, 3),
(1019, N'عيش فينو 5 قطع',           8.00,  10.00, 4),
(1020, N'توست بريوش',              28.00,  35.00, 4),
(1021, N'بسكويت شمعدان',            4.00,   5.00, 4),
(1022, N'كرواسون مولتو',            7.00,   9.00, 4),
(1023, N'كيك تودو',                 9.00,  12.00, 4),
(1024, N'بقسماط',                  18.00,  22.50, 4),
(1025, N'تونة صن شاين',            45.00,  55.00, 5),
(1026, N'فول مدمس أمريكانا',       14.00,  18.00, 5),
(1027, N'صلصة هاينز',              16.00,  20.00, 5),
(1028, N'ذرة حلوة',                24.00,  29.00, 5),
(1029, N'مكرونة الملكة 400 جم',    14.00,  17.00, 5),
(1030, N'أرز الضحى 1 كجم',         32.00,  38.00, 5)
GO

-- ---------- stock (branch, product, quantity, min_quantity) ----------
INSERT INTO stock (branch_number, product_code, quantity, min_quantity)
VALUES
(1,1001,  8,20),(2,1001, 45,20),
(1,1002, 60,20),(2,1002, 50,20),
(1,1003, 25,10),(2,1003, 18,10),
(1,1004, 12, 5),(2,1004,  9, 5),
(1,1005, 30,10),(2,1005, 22,10),
(1,1006, 15, 5),(2,1006, 11, 5),
(1,1007, 70,25),(2,1007, 64,25),
(1,1008, 55,25),(2,1008, 48,25),
(1,1009, 90,30),(2,1009,  5,30),
(1,1010, 40,15),(2,1010, 35,15),
(1,1011, 20, 8),(2,1011, 16, 8),
(1,1012, 10, 5),(2,1012, 10, 5),
(1,1013, 14, 5),(2,1013,  6, 5),
(1,1014, 18, 5),(2,1014, 12, 5),
(1,1015,  3,10),(2,1015, 20,10),
(1,1016, 25,10),(2,1016, 30,10),
(1,1017, 50,15),(2,1017, 45,15),
(1,1018, 40,15),(2,1018, 33,15),
(1,1019, 35,15),(2,1019,  0,15),
(1,1020, 20, 8),(2,1020, 14, 8),
(1,1021,100,30),(2,1021, 75,30),
(1,1022, 45,15),(2,1022, 40,15),
(1,1023, 38,15),(2,1023, 30,15),
(1,1024, 16, 6),(2,1024, 12, 6),
(1,1025, 28,10),(2,1025, 22,10),
(1,1026, 40,15),(2,1026, 36,15),
(1,1027, 24, 8),(2,1027, 20, 8),
(1,1028, 15, 6),(2,1028, 12, 6),
(1,1029, 60,20),(2,1029, 48,20),
(1,1030, 35,12),(2,1030, 28,12)
GO

-- ---------- supplied_products ----------
INSERT INTO supplied_products (supplier_id, product_code, buyprice)
VALUES
(1,1001, 30.00),(1,1002,  6.00),(1,1005, 14.00),(1,1010, 12.00),
(2,1007, 18.00),(2,1008, 18.00),
(3,1001, 31.00),(3,1003, 38.00),(3,1004, 85.00),(3,1006, 70.00),
(3,1009,  6.50),(3,1011, 55.00),(3,1013,210.00),(3,1014, 95.00),
(3,1015, 40.00),(3,1018, 25.00),(3,1025, 45.00),(3,1029, 14.00),
(3,1030, 32.00)
GO

-- ---------- invoice ----------
INSERT INTO invoice (invoice_id, date_of_invoice, branch_number, employee_id, type_of_payment, discount, customer_id)
VALUES
( 1,'2026-11-25T10:15:00',1,102,'cash',         0,    1),
( 2,'2026-11-25T13:40:00',1,103,'visa',         0, NULL),
( 3,'2026-11-26T11:05:00',2,106,'cash',         0,    2),
( 4,'2026-11-27T18:20:00',2,107,'instapay',    10,    5),
( 5,'2026-11-28T09:30:00',1,102,'cash',         0, NULL),
( 6,'2026-11-29T20:10:00',1,103,'visa',        25,    9),
( 7,'2026-11-30T12:00:00',2,106,'smartwallet',  0, NULL),
( 8,'2026-12-01T10:45:00',1,102,'cash',         0,    7),
( 9,'2026-12-01T17:30:00',2,107,'cash',         0, NULL),
(10,'2026-12-02T14:15:00',1,103,'instapay',     5,    2),
(11,'2026-12-03T11:20:00',2,106,'visa',         0,    5),
(12,'2026-12-04T19:05:00',1,102,'cash',         0, NULL),
(13,'2026-12-05T10:00:00',2,107,'visa',        50,    9),
(14,'2026-12-05T16:45:00',1,103,'cash',         0,    3),
(15,'2026-12-06T13:30:00',2,106,'instapay',     0, NULL),
(16,'2026-12-07T09:50:00',1,102,'cash',         0,    6),
(17,'2026-12-07T21:15:00',2,107,'smartwallet',  0,    8),
(18,'2026-12-08T12:40:00',1,103,'visa',        15,    1),
(19,'2026-12-08T18:00:00',2,106,'cash',         0, NULL),
(20,'2026-12-09T11:10:00',1,102,'cash',         0,    5)
GO

-- ---------- sold_product (invoice, product, quantity, price at time of sale) ----------
INSERT INTO sold_product (invoice_id, product_code, quantity, price)
VALUES
( 1,1001, 2, 34.00),( 1,1002, 4,  8.00),( 1,1019, 1, 10.00),
( 2,1013, 1,230.00),( 2,1015, 2, 49.00),
( 3,1007, 3, 20.00),( 3,1021, 5,  5.00),( 3,1025, 2, 55.00),
( 4,1004, 1, 99.00),( 4,1006, 1, 84.00),( 4,1020, 2, 35.00),
( 5,1009, 6,  8.00),( 5,1029, 3, 17.00),
( 6,1013, 1,230.00),( 6,1014, 1,115.00),( 6,1018, 4, 30.00),
( 7,1001, 1, 34.00),( 7,1010, 3, 15.00),
( 8,1001, 2, 36.00),( 8,1003, 1, 45.00),( 8,1026, 2, 18.00),
( 9,1007, 2, 20.00),( 9,1008, 2, 22.00),
(10,1011, 1, 65.00),(10,1023, 4, 12.00),
(11,1007, 4, 22.00),(11,1030, 2, 38.00),(11,1027, 1, 20.00),
(12,1017, 3, 15.00),(12,1016, 1, 27.00),
(13,1013, 2,245.00),(13,1014, 1,115.00),
(14,1002, 6,  8.00),(14,1005, 2, 17.50),(14,1022, 3,  9.00),
(15,1025, 1, 55.00),(15,1029, 2, 17.00),(15,1024, 1, 22.50),
(16,1001, 3, 36.00),(16,1019, 2, 10.00),
(17,1009, 4,  8.00),(17,1021,10,  5.00),
(18,1006, 1, 84.00),(18,1004, 1, 99.00),(18,1020, 1, 35.00),
(19,1015, 1, 49.00),(19,1018, 2, 30.00),(19,1026, 1, 18.00),
(20,1007, 2, 22.00),(20,1010, 2, 15.00),(20,1023, 2, 12.00)
GO

-- ---------- returns ----------
INSERT INTO returns (return_id, invoice_id, product_code, quantity, date_of_return)
VALUES
(1,  1, 1002, 1, '2026-11-27'),
(2,  6, 1018, 2, '2026-12-02'),
(3, 13, 1013, 1, '2026-12-08'),
(4, 17, 1021, 3, '2026-12-09')
GO

-- ---------- prices (price change history) ----------
INSERT INTO prices (price_id, employee_id, product_code, new_price, old_price, date_of_change_price)
VALUES
(1, 101, 1001,  36.00,  34.00, '2026-12-01'),
(2, 105, 1007,  22.00,  20.00, '2026-12-03'),
(3, 101, 1013, 245.00, 230.00, '2026-12-05')
GO

select * from employee
select * from sold_product
select * from prices