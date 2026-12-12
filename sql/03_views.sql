use SupermarketPOS
go 
create or alter view vw_invoice_details
as 
select i.invoice_id , date_of_invoice , branch_name 
, employee_name , isnull( customer_name,N'عميل غير مسجل') as customer_name , product_name , quantity , price , (quantity * price) as total
 from invoice i inner join sold_product sp on i.invoice_id = sp.invoice_id
 left join customer c on c.customer_id = i.customer_id
 inner join branch b on b.branch_number = i.branch_number
 inner join products p on p.product_code = sp.product_code
 inner join employee e on e.employee_id = i.employee_id
