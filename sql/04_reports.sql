 select branch_name , sum(total) as total_sales from vw_invoice_details
 group by  branch_name 

 select top 5 (product_name) , sum(quantity) as total_quantity from vw_invoice_details
 group by product_name
 order by total_quantity desc

 with vip_product as(
 select departement_name , product_name ,sum(quantity) as total_quantity
 ,row_number() over (partition by departement_name order by sum(quantity) desc) as rn
 from products p , departement d , sold_product s
 where p.departement_number = d.departement_number
 and p.product_code = s.product_code
 group by departement_name , product_name 

 )
 select * from vip_product
 where total_sales = 1
  order by total_quantity desc