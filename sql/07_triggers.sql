create or alter trigger trg_change_price
on products
after update
as 
begin
declare @last_price_id int
set @last_price_id = (select isnull(max(price_id) ,0)+1 from prices  )
insert into prices( price_id ,product_code ,new_price , old_price , date_of_change_price)
select @last_price_id + row_number() over (order by i.product_code)
,i.product_code ,i.saleprice, d.saleprice 
, getdate() from deleted d, inserted i 
where d.product_code = i.product_code AND i.saleprice <> d.saleprice
end
go
UPDATE products SET saleprice = 38 WHERE product_code = 1001;
SELECT * FROM prices;
UPDATE products SET saleprice = 35 WHERE product_code = 1001;
SELECT * FROM prices;
UPDATE products SET saleprice = saleprice + 1 WHERE departement_number = 1;
SELECT * FROM prices;