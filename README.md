# 🛒 Supermarket POS Database

A **SQL Server** database for a multi-branch supermarket **Point of Sale (POS)** system.
It is built for supermarket and mall owners who need to manage several branches from one place: products, stock per branch, employees and their roles, sales, returns and price changes.

The database is designed to be the **backend data layer** of a POS application: business rules and protections live inside the database (stored procedures, triggers, constraints and permissions), so no application can bypass them.

---

## 📐 Database Design

### ERD (Chen notation)
![ERD](docs/erd.png)

### Schema (SSMS diagram)
![Schema](docs/schema.png)

> The editable ERD source is in [`docs/pos.drawio`](docs/pos.drawio).

---

## 🗂️ Tables

| Table | Description |
|---|---|
| `branch` | Supermarket branches and the manager of each branch |
| `employee` | Employees, their branch and their job (`manager` / `cashier` / `storekeeper`) |
| `departement` | Product departments |
| `products` | Products with buy price, sale price and department |
| `stock` | Quantity of every product in every branch, with a minimum quantity |
| `supplier` | Suppliers |
| `supplied_products` | Which supplier supplies which product (M:N) |
| `customer` | Registered customers |
| `invoice` | Invoice header: branch, cashier, customer, payment type, discount, date |
| `sold_product` | Invoice details: products, quantities and the sale price at the time of sale |
| `returns` | Returned items |
| `prices` | Price change history (filled automatically by a trigger) |

---

## ⚙️ Features

### Stored Procedures
| Procedure | What it does |
|---|---|
| `sp_create_invoice` | Opens a new invoice and returns its number. Only a **cashier of the same branch** can open it. |
| `sp_add_invoice_item` | Adds a product to an invoice inside a **transaction**: checks the quantity and the branch stock, reduces the stock, and if the product is already on the invoice it **increases its quantity** instead of adding a new line. |
| `sp_return_invoice_item` | Returns an item inside a **transaction**: the invoice must be within **14 days**, and the returned quantity can't be more than what was sold minus what was already returned. The stock is increased back. |

Every rule has its own error number (`50001`, `50003`, `50005`, `50006`, `50007`, `50009`, `50010`) so the backend application can show a clear message for each case.

### Trigger
- `trg_change_price`: whenever a product's sale price changes, the old and new prices are saved automatically in `prices`.
  It ignores updates that don't change the price, and it supports updating many products in one statement.

### Functions
| Function | Returns |
|---|---|
| `fn_invoice_id_total` | Invoice total after discount |
| `fn_product_stock` | Stock quantity of a product in a branch |
| `fn_customer_total_spent` | Total amount a customer has spent |
| `fn_product_profit` | Total profit of a product |
| `fn_stock_status` | `ok` / `low` / `out of stock` |

### View
- `vw_invoice_details`: full invoice details (branch, cashier, customer, products, totals). Unregistered customers are shown as *عميل غير مسجل*.

### Reports
Sales per branch, top 5 products, best product in each department, profit per product, low stock, products never sold, top cashiers, and customer classification (VIP / normal).

### Indexes
Non-clustered indexes on the columns used most in searches and joins:
`sold_product(product_code)`, `invoice(customer_id)`, `invoice(branch_number)`.
The execution plan changed from **Clustered Index Scan** to **Index Seek**.

### Security (role-based access)
| Action | Cashier | Storekeeper | Manager |
|---|:---:|:---:|:---:|
| Create invoices and sell | ✅ | ❌ | ✅ |
| Returns | ✅ | ❌ | ✅ |
| View / update stock | ❌ | ✅ | ✅ |
| Change prices | ❌ | ❌ | ✅ |
| View reports | ❌ | ❌ | ✅ |
| Delete invoices | ❌ | ❌ | ❌ |

The cashier has **no direct access to any table**. It can only run the stored procedures, so every sale goes through the business rules.

---

## ▶️ How to Run

Requirements: **SQL Server 2016 SP1 or later** and **SSMS**.

Open the files in the `sql` folder in SSMS and run them **in order**:

| # | File | Content |
|---|---|---|
| 01 | `01_create_tables.sql` | Creates the database, tables and constraints (drops the old database first) |
| 02 | `02_seed_data.sql` | Sample data: 2 branches, 8 employees, 30 products, 20 invoices… |
| 03 | `03_views.sql` | Views |
| 04 | `04_reports.sql` | Reports |
| 05 | `05_functions.sql` | Functions |
| 06 | `06_procedures.sql` | Stored procedures |
| 07 | `07_triggers.sql` | Triggers |
| 08 | `08_indexes.sql` | Indexes |
| 09 | `09_security.sql` | Roles, logins, users and permissions |
| 10 | `10_tests.sql` | Tests for everything, with the expected result next to each test |

> ⚠️ `09_security.sql` creates **server logins** with demo passwords. Use it on a local / test server only.

---

## 📝 Assumptions (Business Decisions)

- **One price for all branches.** Price changes are a market-wide decision, so the price history doesn't record which employee changed it.
- **Invoices are never deleted.** Mistakes are fixed with a return, so the sales history stays complete (audit trail).
- **Returns are allowed within 14 days only**, and a customer can't return more than they bought.
- **The sale price is saved on each invoice line**, so later price changes don't affect old invoices.
- **Unregistered customers can buy.** `customer_id` on the invoice is optional.
- **The discount is per invoice**, not per product.
- **`buyprice` is the current buy price** (no buy price history).
- **New IDs use `MAX + 1`.** Good for this project; `IDENTITY` is better for many cashiers at the same time.

---

## 🚀 Future Improvements

- Promotions / offers table
- Central warehouse and transfers between branches
- Return header / details (one return document with many items)
- Buy price history
- Automatic low-stock alerts
- `IDENTITY` columns instead of `MAX + 1`
- A **C# / ASP.NET Core API** on top of this database

---

## 👤 Author

**Mohamed Saleh**: aspiring .NET Backend Developer.
