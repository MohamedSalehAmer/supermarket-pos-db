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

-- Report 4: Profit per product
-- (uses the actual sale price stored in sold_product)

select product_name , sum(quantity) as total_quantity ,sum ((sd.price - buyprice) * quantity) as total_profit
from products  p, sold_product sd
where p.product_code = sd.product_code
group by product_name
order by total_profit desc;


-- Report 5: Low stock products (quantity at or below minimum) per branch

select b.branch_name , p.product_name , quantity , min_quantity 
from branch b inner join stock s on b.branch_number = s.branch_number
inner join products p on s.product_code = p.product_code
where quantity <= min_quantity;


-- Report 6: Products that were never sold

select p.product_code , p.product_name from products p left join sold_product sd
on sd.product_code = p.product_code
where sd.product_code is null;


-- Report 7: Top cashiers by total sales

select employee_name , count (distinct (i.invoice_id)) as invoices_count,sum(sd.price * quantity) as total_sales
from employee e , invoice i ,sold_product sd
where e.employee_id = i.employee_id
and sd.invoice_id = i.invoice_id
group by employee_name
order by total_sales desc;


-- Report 8: Customer classification (VIP / normal / no purchases)

select c.customer_name ,isnull(sum(price * quantity),0) as  total_spent ,
case 
	when sum(price * quantity) > 500 then 'vip'
	when sum(price * quantity) <= 500 then 'normal'
	else 'no purchases'
end as  customer_type 
from customer c left join invoice i on i.customer_id = c.customer_id
left join sold_product sd on i.invoice_id = sd.invoice_id
group by customer_name
order by total_spent desc;