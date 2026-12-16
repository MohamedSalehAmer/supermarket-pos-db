go
CREATE NONCLUSTERED INDEX ix_sold_product_product_code
ON sold_product (product_code);

create nonclustered index ix_invoice_customer_id
on invoice(customer_id)

create nonclustered index ix_invoice_branch_number 
on invoice(branch_number)
