# E-commerce Sales Analysis: Excel, SQL and Power BI

I analysed 250,000 orders from a synthetic Indian e-commerce dataset (Jun 2024 to Jun 2026). I built the same analysis three times, in **Excel**, **MySQL** and **Power BI**, and checked that all three give the same numbers.

![Power BI overview](powerbi_overview.png)

**Quick facts (Delivered orders only)**

| Measure | Value |
|---|---|
| Revenue | Rs 474.16 crore (Rs 4,74,15,66,354.41) |
| Delivered orders | 2,00,139 |
| Average order value | Rs 23,691.37 |
| Cancellation rate | 5.0% |
| Return rate | 5.0% |

---

## 1. Dataset

Three CSV files from Kaggle (synthetic data, so the patterns are very uniform):

| File | Rows | Columns | What it holds |
|---|---|---|---|
| sales.csv | 250,000 | 21 | One row per order |
| customers.csv | 40,000 | 15 | One row per customer |
| products.csv | 2,000 | 12 | One row per product |

## 2. Tools

| Stage | Tool | What I did |
|---|---|---|
| 1 | Excel | Power Query, Data Model (star schema), DAX measures, PivotTables, dashboard |
| 2 | MySQL Workbench | Rebuilt the cleaned tables and all 10 questions in SQL |
| 3 | Power BI Desktop | Power Query cleaning, data model, DAX measures, one-page dashboard |

![Excel dashboard](Excel_Dashboard.png)

## 3. Questions answered

1. How does revenue change month by month?
2. Which categories earn the most?
3. Do cancellation and return rates differ by category?
4. How much revenue comes from each payment mode, and do rates differ?
5. Which age groups earn the most?
6. How much does each registered customer bring, by age group?
7. Which states and cities earn the most?
8. How do the three coupons compare?
9. Does delivery time differ by state?
10. Do bigger discounts sell more units?

## 4. Definitions

I fixed these before analysing, so every number means the same thing in all three tools.

- **Revenue** = sum of Total_Amount where Order_Status = 'Delivered'.
- **AOV** = revenue / number of delivered orders.
- **Cancellation and return rates** use **all** orders as the base.
- **Revenue per customer** = revenue / **all registered customers** in the group, including customers with no Delivered order. Dividing by buying customers only gives about 0.6% higher numbers. For ages 26-35 that is 147,084.81 instead of 145,996.76.

## 5. Data cleaning decisions

| # | Problem found | Decision |
|---|---|---|
| 1 | Every order has a Delivery_Date, even Cancelled, Processing, Shipped and Returned ones | Delivery_Days is calculated only for Delivered orders |
| 2 | 5 orders have a negative Total_Amount (DIWALI100, a Rs 100 coupon on tiny orders) | Kept and flagged |
| 3 | Rating and Review_Text are blank for about 52% of orders (only Delivered orders can be rated) | Left blank (NULL) |
| 4 | Pincode looks like a number | Stored as text |
| 5 | Customer_Name, Email and Phone are personal data | Removed |
| 6 | State has "UP" for 5,218 customers | Changed to "Uttar Pradesh" |
| 7 | Delhi appears as three city labels (Delhi NCR, New Delhi, Dwarka) | Kept as they are, and Delhi is reported at state level |
| 8 | Total_Orders and Total_Spent in customers.csv do not match sales for 28,523 of 40,000 customers | Removed, and calculated from sales instead |
| 9 | Revenue should not include orders that never arrived | Revenue counts Delivered orders only |
| 10 | City, State, Customer_Age and Customer_Age_Group appear in both sales and customers | Removed from sales, because a customer's city belongs to the customer table |

## 6. Key findings

All numbers are for Delivered orders unless stated.

1. **Revenue is flat.** It stays near Rs 19 crore a month. The highest month is Mar 2026 (Rs 19.91 crore) and the lowest is Feb 2025 (Rs 17.21 crore, a 28-day month). There is no festive spike.
2. **Electronics brings most of the revenue.** It earns Rs 344.33 crore, which is 72.6% of the total. Home is next at Rs 57.33 crore.
3. **About 10% of orders are cancelled or returned.** The rate is 5.0% for each. It stays between 4.9% and 5.1% in every category and payment mode.
4. **Customers aged 26-35 bring the most revenue.** They earn Rs 205.3 crore (43.3%). Per registered customer, under-46 customers earn about 3.3 times more than customers aged 46 and above (about Rs 1.2 to 1.5 lakh against about Rs 41,000).
5. **UPI is the most used payment mode.** It brings 53.55% of revenue, followed by COD at 31.11%. COD is not worse than the others: its cancellation rate is 4.90% and its return rate is 5.10%, and the gaps between modes are under 0.2 points.
6. **Delhi is reported at state level.** Delhi earns Rs 38.17 crore, 7th of 10 states. A city ranking is misleading because Delhi is split across three labels. Uttar Pradesh is first at Rs 61.87 crore.
7. **Coupon orders compared with no-coupon orders (all orders):**

   | Coupon | Avg order value | Avg discount | Order value minus no-coupon order value minus discount |
   |---|---|---|---|
   | None | 23,884.46 | 0 | |
   | DIWALI100 | 24,500.17 | 100.00 | +515.71 |
   | FLAT50 | 24,204.29 | 50.00 | +269.83 |
   | SAVE10 | 24,247.08 | 2,424.71 | -2,062.09 |

   SAVE10 orders are only about Rs 363 bigger than no-coupon orders, but the average discount is about Rs 2,425. This shows an **association, not a cause**: the data cannot say why customers chose a coupon. There is also no cost data, so this is about order value, not profit.
8. **Delivery takes about 4.5 days everywhere.** The fastest state (West Bengal, 4.4908) and the slowest (Gujarat, 4.5128) differ by about 0.02 days, so there is nothing to act on.
9. **Discount size and units sold show no clear link.** Units per product by discount band are 124.19, 123.35, 122.94 and 127.90 from the smallest band to the biggest. They go down first and rise only in the last band, by about 3%.

## 6.1 Results to compare against (Delivered orders)

| Check | Value |
|---|---|
| Order status counts | Delivered 200,139 / Processing 12,402 / Returned 12,493 / Cancelled 12,507 / Shipped 12,459 (total 250,000) |
| Revenue share by payment mode | UPI 53.55%, COD 31.11%, Debit Card 10.62%, Credit Card 4.72% |
| Revenue per registered customer | 26-35: 145,996.76 / 36-45: 145,322.84 / 18-25: 120,479.47 / 56-65: 41,910.50 / 46-55: 41,650.43 / 65+: 40,200.59 |

---

## 7. SQL stage (MySQL)

Database: `ecommerce_db`, with three tables loaded from the cleaned CSV files.

| Table | Rows | Columns |
|---|---|---|
| products | 2,000 | 12 |
| customers | 40,000 | 10 |
| sales | 250,000 | 17 |

- `01_setup.sql` creates the tables and loads the data. File paths are replaced with `path/to/...`.
- `02_business_questions.sql` answers all 10 questions. Every result matches the Excel numbers.
- **Load checks:** `COUNT(Rating)` = 120,030 and `COUNT(Coupon_Code)` = 50,185.
- **Hardest idea:** revenue per registered customer needs a `LEFT JOIN` with the Delivered condition in the `ON` clause, not in `WHERE`. In `WHERE`, customers with no Delivered orders would disappear, and the average would be wrong.

## 8. Power BI stage

I rebuilt the analysis in Power BI Desktop from the three CSV files, using Power Query for cleaning. I did not connect to MySQL. A CSV-based report needs no database driver, and anyone can rebuild it from the Kaggle files.

**Data model.** `sales` sits in the middle, with `customers`, `products` and a `Calendar` table around it (a star schema).

| From | To | Type |
|---|---|---|
| sales[Customer_ID] | customers[Customer_ID] | many to one, single direction |
| sales[Product_ID] | products[Product_ID] | many to one, single direction |
| sales[Order_Date] | Calendar[Date] | many to one, single direction |

The "1" side means each ID appears once (one row per customer or product). The "many" side means an ID can appear in many orders.

**Main measures.** The full list is in [`03_powerbi_dax.dax`](03_powerbi_dax.dax), with the expected result written next to each one.

| Measure | What it does |
|---|---|
| Revenue | Adds up Total_Amount for Delivered orders only |
| AOV | Revenue divided by the number of Delivered orders |
| Cancellation Rate | Cancelled orders divided by **all** orders |
| Revenue per Customer | Revenue divided by **all registered customers** in the group |

**Dashboard.** One page, with 5 KPI cards (revenue in crore, delivered orders, AOV, cancellation rate, return rate) and 5 charts (monthly revenue, category, payment mode, age group, state), plus a footnote and key findings.

**How I checked it.** I ran each measure in DAX query view and compared it with the Excel and SQL numbers, including the exact order counts behind the rates. I also checked that group totals add up to total revenue (for example, the 10 states add up to Rs 4,74,15,66,354.41), which shows the joins lost no rows.

## 9. What I learned

- **Check data types first.** Five money columns were loaded as text, so they could not be summed until I fixed them.
- **A line chart must be in time order.** Mine was first sorted by revenue, which made flat sales look like a decline.
- **WHERE and ON are not the same in a LEFT JOIN.** This was the hardest idea in the SQL stage.
- **A check can break the data.** A row-count step I added in Power Query would have loaded one number instead of a table. I removed it before loading.
- **Count the right thing.** I mixed up orders and customers more than once, so I now check every count against the table's grain (one row per what?).

## 10. Limits

- The data is **synthetic** and very uniform, so real patterns (seasons, strong differences between groups) are missing.
- There is **no cost data**, so everything is revenue, not profit.
- Coupon results show **association, not causation**.
- The age labels "56-65" and "65+" overlap at 65, which is a quirk of the dataset.
- Delhi is split across three city labels, so city rankings are unreliable for Delhi.

## 11. Files

| File | What it is |
|---|---|
| `01_setup.sql` | Creates the MySQL tables and loads the data |
| `02_business_questions.sql` | The 10 business questions in SQL |
| `03_powerbi_dax.dax` | All DAX measures and checking queries |
| `powerbi_overview.png` | Picture of the Power BI dashboard |

**To rebuild it:** download the three CSV files from Kaggle, apply the 10 cleaning decisions above, then load them into Excel, MySQL or Power BI.

*Project by GitHub user Shivansh-yadav07. Data: synthetic Kaggle dataset.*
