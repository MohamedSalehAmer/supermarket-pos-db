use SupermarketPOS
go 

create or alter function fn_invoice_id_total (@invoice_id int )
returns decimal(10,2) 
as 
begin 
	declare @total_price_after_discount decimal(10,2)
	set @total_price_after_discount = (select (sum( price * quantity) - discount) as total_price_after_discount
from invoice i, sold_product sd
where i.invoice_id = sd.invoice_id
and sd.invoice_id = @invoice_id
group by discount)
return @total_price_after_discount
end

go
create or alter function fn_product_stock (@branch_number int , @product_code int)
returns int
as 
begin
	declare @stock_quantity int 
	set @stock_quantity = (select quantity from stock
	where branch_number = @branch_number and product_code = @product_code)
	return @stock_quantity
end