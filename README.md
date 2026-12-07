# E-commerce Sales Analysis (Excel + MySQL)

Analysis of two years of Indian e-commerce orders (Jun 2024 - Jun 2026). The goal is to answer 10 business questions about revenue, products, customers, payments, coupons and delivery. Every answer was built in **Excel** and then re-built in **MySQL**, and the two results match.

> **Note:** the data is synthetic (from Kaggle) and very uniform, so many results look flat. This project is for practising the analysis method, not for drawing real business conclusions.

## Data

| File | Rows | Columns | What it holds |
|---|---|---|---|
| `sales.csv` | 250,000 | 21 | One row per order |
| `customers.csv` | 40,000 | 15 | One row per customer |
| `products.csv` | 2,000 | 12 | One row per product |

## Tools

- **Excel:** Power Query (cleaning), Data Model (star schema), Power Pivot (DAX measures), PivotTables, dashboard
- **MySQL:** table setup, data loading, cleaning, and all analysis queries
- **Power BI:** planned (not done yet)

## Definitions

- **Revenue** = `Total_Amount` of **Delivered** orders only. About 10% of orders are Cancelled or Returned and bring no revenue.
- **Average order value (AOV)** = revenue / number of Delivered orders.
- **Cancellation and return rates** use **all** orders as the base.
- **Revenue per customer** = revenue / **all registered customers** in the group, including customers with no Delivered order.

## Data cleaning decisions

1. Every order has a `Delivery_Date`, even Cancelled, Processing, Shipped and Returned ones. Delivery days are calculated for Delivered orders only.
2. 5 orders have a negative `Total_Amount` (a Rs 100 DIWALI100 coupon on a tiny order). Kept and flagged.
3. `Rating` and `Review_Text` are blank for about 52% of orders. Only Delivered orders can be rated, so blanks were left as NULL.
4. `Pincode` stored as text.
5. `Customer_Name`, `Email` and `Phone` removed (privacy, not needed).
6. State `UP` changed to `Uttar Pradesh`.
7. Delhi appears as 3 city labels (Delhi NCR, New Delhi, Dwarka). Kept as is. Delhi is reported at state level.
8. `Total_Orders` and `Total_Spent` in `customers` do not match `sales` for 28,523 of 40,000 customers. Removed and calculated from `sales`.
9. Revenue counts Delivered orders only.
10. `City`, `State`, `Customer_Age` and `Customer_Age_Group` were duplicated in `sales` and `customers`. Removed from `sales`.

## Headline numbers (Delivered orders)

| Metric | Value |
|---|---|
| Revenue | Rs 474.16 crore (Rs 4,74,15,66,354.41) |
| Delivered orders | 2,00,139 |
| Average order value | Rs 23,691.37 |
| Cancellation rate | 5.0% |
| Return rate | 5.0% |

## Key findings

1. **Monthly revenue is flat at about Rs 19 crore.** Highest is Mar 2026 (Rs 19.91 crore). Lowest is Feb 2025 (Rs 17.21 crore, a 28-day month). There is no festive spike.
2. **Electronics earns 72.6% of revenue** (Rs 344.33 crore from 66,757 units). Home, Sports and Fashion follow. Books is the smallest (Rs 1.49 crore).
3. **Cancellations and returns are about 5% in every category** (range 4.9% to 5.1%) and in every payment mode (within 0.2 percentage points).
4. **UPI brings 53.55% of revenue**, COD 31.11%, Debit Card 10.62%, Credit Card 4.72%.
5. **Age 26-35 brings Rs 205.3 crore (43% of revenue).** Customers under 46 earn about 3.3 times more per customer than customers 46 and above.
6. **Revenue is spread evenly across places.** Top states: Uttar Pradesh (Rs 61.87 crore), Rajasthan (Rs 60.47 crore), Haryana (Rs 59.77 crore). All 39 cities earn between Rs 10.8 and 13.6 crore. Madurai is the top city (2.9%).
7. **Coupons:** after subtracting the discount, DIWALI100 is +Rs 515.71 and FLAT50 is +Rs 269.83 per order compared with no coupon. SAVE10 is -Rs 2,062.09. SAVE10 is the coupon to reconsider.
8. **Delivery takes 4.50 days on average.** The fastest and slowest states differ by only about 0.02 days, so there is nothing to act on.
9. **Discount level does not show a clear effect on units sold per product.** The four discount bands range from 122.94 to 127.90 units per product.

## SQL

I did the same analysis in MySQL to check the Excel numbers.

- `01_setup.sql` creates the database and the three tables (with the cleaning decisions already applied), loads the three CSV files, and changes `UP` to `Uttar Pradesh`.
- `02_business_questions.sql` has the KPI queries and one query for each business question.

The SQL results match Excel: revenue (Rs 4,74,15,66,354.41), delivered orders (2,00,139), AOV, the cancellation and return rates, and all 10 business questions.

For revenue per customer I divide by all registered customers (for example 26-35: Rs 1,45,996.76). If I divide only by customers who have a Delivered order, the numbers become about 0.6% higher (26-35: Rs 1,47,084.81). I chose the first one because it shows the value of the whole customer base.

To run the files, replace each `path/to/...csv` in `01_setup.sql` with your own file path and run it in MySQL Workbench.

## What I learned

- **Loading data carefully.** I learned that the column list in `LOAD DATA` needs one entry for every column in the CSV, or the values shift to the wrong columns. Now I check the first 5 rows after every load.
- **JOIN vs LEFT JOIN.** A plain `JOIN` dropped customers with no Delivered order and gave Rs 1,46,235.56 for age 36-45. A `LEFT JOIN` with the Delivered condition in `ON` kept them and gave Rs 1,45,322.84, which matches Excel.
- **Check totals after every join.** The group revenues must add up to the total revenue. If they don't, the join lost or repeated rows.

## Limits

- The data is synthetic and uniform, so real data would show more variation.
- There is no cost data, so this analysis shows revenue, not profit.
- Coupon findings show an association, not proof that a coupon caused higher order values.

## Author

** Shivansh-yadav07 [Shivansh Yadav] ** - BS Applied AI and Data Science, IIT Jodhpur

LinkedIn: [www.linkedin.com/in/shivansh-yadav-b9b31530b]
E-commerce Sales Analysis (Excel + MySQL)

Analysis of two years of Indian e-commerce orders (Jun 2024 - Jun 2026). The goal is to answer 10 business questions about revenue, products, customers, payments, coupons and delivery. Every answer was built in Excel and then re-built in MySQL, and the two results match.

Note: the data is synthetic (from Kaggle) and very uniform, so many results look flat. This project is for practising the analysis method, not for drawing real business conclusions.

Data
File	Rows	Columns	What it holds
sales.csv	250,000	21	One row per order
customers.csv	40,000	15	One row per customer
products.csv	2,000	12	One row per product
Tools
Excel: Power Query (cleaning), Data Model (star schema), Power Pivot (DAX measures), PivotTables, dashboard
MySQL: table setup, data loading, cleaning, and all analysis queries
Power BI: planned (not done yet)
Definitions
Revenue = Total_Amount of Delivered orders only. About 10% of orders are Cancelled or Returned and bring no revenue.
Average order value (AOV) = revenue / number of Delivered orders.
Cancellation and return rates use all orders as the base.
Revenue per customer = revenue / all registered customers in the group, including customers with no Delivered order.
Data cleaning decisions
Every order has a Delivery_Date, even Cancelled, Processing, Shipped and Returned ones. Delivery days are calculated for Delivered orders only.
5 orders have a negative Total_Amount (a Rs 100 DIWALI100 coupon on a tiny order). Kept and flagged.
Rating and Review_Text are blank for about 52% of orders. Only Delivered orders can be rated, so blanks were left as NULL.
Pincode stored as text.
Customer_Name, Email and Phone removed (privacy, not needed).
State UP changed to Uttar Pradesh.
Delhi appears as 3 city labels (Delhi NCR, New Delhi, Dwarka). Kept as is. Delhi is reported at state level.
Total_Orders and Total_Spent in customers do not match sales for 28,523 of 40,000 customers. Removed and calculated from sales.
Revenue counts Delivered orders only.
City, State, Customer_Age and Customer_Age_Group were duplicated in sales and customers. Removed from sales.
Headline numbers (Delivered orders)
Metric	Value
Revenue	Rs 474.16 crore (Rs 4,74,15,66,354.41)
Delivered orders	2,00,139
Average order value	Rs 23,691.37
Cancellation rate	5.0%
Return rate	5.0%
Key findings
Monthly revenue is flat at about Rs 19 crore. Highest is Mar 2026 (Rs 19.91 crore). Lowest is Feb 2025 (Rs 17.21 crore, a 28-day month). There is no festive spike.
Electronics earns 72.6% of revenue (Rs 344.33 crore from 66,757 units). Home, Sports and Fashion follow. Books is the smallest (Rs 1.49 crore).
Cancellations and returns are about 5% in every category (range 4.9% to 5.1%) and in every payment mode (within 0.2 percentage points).
UPI brings 53.55% of revenue, COD 31.11%, Debit Card 10.62%, Credit Card 4.72%.
Age 26-35 brings Rs 205.3 crore (43% of revenue). Customers under 46 earn about 3.3 times more per customer than customers 46 and above.
Revenue is spread evenly across places. Top states: Uttar Pradesh (Rs 61.87 crore), Rajasthan (Rs 60.47 crore), Haryana (Rs 59.77 crore). All 39 cities earn between Rs 10.8 and 13.6 crore. Madurai is the top city (2.9%).
Coupons: after subtracting the discount, DIWALI100 is +Rs 515.71 and FLAT50 is +Rs 269.83 per order compared with no coupon. SAVE10 is -Rs 2,062.09. SAVE10 is the coupon to reconsider.
Delivery takes 4.50 days on average. The fastest and slowest states differ by only about 0.02 days, so there is nothing to act on.
Discount level does not show a clear effect on units sold per product. The four discount bands range from 122.94 to 127.90 units per product.
SQL

I did the same analysis in MySQL to check the Excel numbers.

01_setup.sql creates the database and the three tables (with the cleaning decisions already applied), loads the three CSV files, and changes UP to Uttar Pradesh.
02_business_questions.sql has the KPI queries and one query for each business question.

The SQL results match Excel: revenue (Rs 4,74,15,66,354.41), delivered orders (2,00,139), AOV, the cancellation and return rates, and all 10 business questions.

For revenue per customer I divide by all registered customers (for example 26-35: Rs 1,45,996.76). If I divide only by customers who have a Delivered order, the numbers become about 0.6% higher (26-35: Rs 1,47,084.81). I chose the first one because it shows the value of the whole customer base.

To run the files, replace each path/to/...csv in 01_setup.sql with your own file path and run it in MySQL Workbench.

What I learned
Loading data carefully. I learned that the column list in LOAD DATA needs one entry for every column in the CSV, or the values shift to the wrong columns. Now I check the first 5 rows after every load.
JOIN vs LEFT JOIN. A plain JOIN dropped customers with no Delivered order and gave Rs 1,46,235.56 for age 36-45. A LEFT JOIN with the Delivered condition in ON kept them and gave Rs 1,45,322.84, which matches Excel.
Check totals after every join. The group revenues must add up to the total revenue. If they don't, the join lost or repeated rows.
Limits
The data is synthetic and uniform, so real data would show more variation.
There is no cost data, so this analysis shows revenue, not profit.
Coupon findings show an association, not proof that a coupon caused higher order values.
Author

** Shivansh-yadav07 [Shivansh Yadav] ** - BS Applied AI and Data Science, IIT Jodhpur

LinkedIn: [www.linkedin.com/in/shivansh-yadav-b9b31530b]
