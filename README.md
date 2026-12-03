# Indian E-commerce Sales Analysis (Excel)

An end-to-end analysis of 250,000 e-commerce orders (June 2024 - June 2026): data cleaning in Power Query, a star-schema data model, DAX measures, and an interactive-style Excel dashboard that answers 10 business questions.

> **Note:** The dataset is synthetic (generated, not from a real company). It is used here to practise a realistic analytics workflow. Findings describe this dataset only.

![Excel dashboard](dashboard_excel.png)

---

## Key Results

| Metric | Value |
|---|---|
| Total revenue (Delivered orders only) | Rs 474.16 crore (Rs 4,74,15,66,354) |
| Delivered orders | 2,00,139 |
| Average order value | Rs 23,691 |
| Cancellation rate | 5.0% |
| Return rate | 5.0% |

**Revenue definition:** only orders with status `Delivered` count as revenue. Cancelled and Returned orders earn nothing, and Processing/Shipped orders are not yet confirmed. Together, cancelled and returned orders carry about 10% of total order value.

---

## Dataset

Source: Kaggle - *[https://www.kaggle.com/datasets/jatinkhandelwal112/indian-e-commerce-sales-analytics-dataset]*

| Table | Rows | Columns | What it holds |
|---|---|---|---|
| `sales` | 250,000 | 21 | One row per order: dates, quantity, prices, coupon, payment mode, status, rating |
| `customers` | 40,000 | 15 | Customer details, city, state, age group, tier |
| `products` | 2,000 | 12 | Product name, category, brand, price, discount |

---

## Tools and Skills

- **Excel (Microsoft 365):** PivotTables, PivotCharts, dashboard design
- **Power Query:** data cleaning and transformation
- **Data Model / Power Pivot:** relationships between tables, DAX measures
- **Analysis skills:** data quality checks, business-question design, KPI definition, communicating findings

---

## Data Model

The workbook uses a star schema:

```
            dim_date
               |
customers --- sales --- products
```

- **Fact table:** `sales` (one row per order)
- **Dimension tables:** `customers`, `products`, `dim_date` (a calendar table created in Power Query)
- **Relationships (many-to-one):** `sales[Customer_ID]` to `customers[Customer_ID]`, `sales[Product_ID]` to `products[Product_ID]`, `sales[Order_Date]` to `dim_date[Date]`

---

## Data Cleaning Decisions

Every issue found, what was decided, and why.

| # | Problem found | Decision | Reason |
|---|---|---|---|
| 1 | All orders (including Cancelled, Processing, Shipped, Returned) have a `Delivery_Date` | Added `Delivery_Days`, filled only for Delivered orders | A delivery date on an order that never arrived is meaningless and would distort delivery-time analysis |
| 2 | 5 orders have a negative `Total_Amount` (the DIWALI100 coupon of Rs 100 exceeds order value plus shipping) | Kept the rows, added `Negative_Total_Flag` | Only 5 of 250,000 rows. Financial data should not be silently changed. Also a finding: the coupon has no minimum order value |
| 3 | `Rating` and `Review_Text` are blank for about 52% of orders | Left blank | Only Delivered orders can be rated. Filling blanks would invent data |
| 4 | `Pincode` stored as a number | Changed to text | It is an identifier, not a quantity |
| 5 | `Customer_Name`, `Email`, `Phone` are personal data and answer no business question | Removed | Privacy, smaller model, cleaner field list |
| 6 | State written as `UP` instead of `Uttar Pradesh` | Replaced with the full name | Consistent names |
| 7 | Delhi appears under three city labels: `Delhi NCR`, `New Delhi`, `Dwarka` | Kept labels, report Delhi at state level | The labels overlap but are not clear errors. Splitting changes the city ranking |
| 8 | `Total_Orders` and `Total_Spent` in `customers` do not match `sales` for 28,523 of 40,000 customers | Removed both columns. Customer totals are calculated from `sales` | The summary columns cannot be trusted. `sales` is the source of truth |
| 9 | `Total_Amount` includes Cancelled, Returned, Processing and Shipped orders | Added `Is_Revenue` (Yes only for Delivered) | Revenue should only include completed sales |
| 10 | `City`, `State`, `Customer_Age`, `Customer_Age_Group` are duplicated in `sales` and `customers` (100% match) | Removed from `sales`, kept in `customers` | Avoids duplication in the data model |

Duplicate check: `Order_ID`, `Customer_ID` and `Product_ID` are unique in their tables.

---

## Business Questions and Findings

| # | Question | Finding |
|---|---|---|
| 1 | How does monthly revenue change? Is there a festive spike? | Revenue is stable at about Rs 19 crore per month. Highest: March 2026 (Rs 19.91 crore). Lowest: February 2025 (Rs 17.21 crore), mainly because February has 28 days. No clear festive spike |
| 2 | Which categories earn the most revenue and sell the most units? | Electronics earns Rs 344.3 crore (72.6% of revenue) and sells 66,757 units (27% of units), so it sells higher-priced items. Books earns the least (Rs 1.49 crore, 0.3%) |
| 3 | Which categories lose the most orders to cancellation and returns? | About 5% cancelled and 5% returned in every category (range 4.9% to 5.1%). No category stands out |
| 4 | Do COD orders get cancelled or returned more? | No. COD has 4.90% cancelled and 5.10% returned, within 0.2 percentage points of the other payment modes |
| 5 | Which payment mode brings the most revenue? | UPI 53.55%, COD 31.11%, Debit Card 10.62%, Credit Card 4.72% |
| 6 | Which age group brings the most revenue per customer? | Ages 26-35 bring the most revenue (Rs 205.3 crore, 43% of the total) and the most revenue per customer (Rs 1.46 lakh). Under-46 groups earn about 3.3 times more per customer than 46+ groups |
| 7 | Which states and cities bring the most revenue? | Top states: Uttar Pradesh (Rs 61.87 crore), Rajasthan (Rs 60.47 crore), Haryana (Rs 59.77 crore), within about 4% of each other. Revenue is spread evenly across 39 cities; Madurai leads narrowly with Rs 13.60 crore (2.9%) |
| 8 | Do coupons increase order value or just reduce revenue? | Coupon orders have 1.3% to 2.6% higher order values. Fixed-amount coupons (DIWALI100, FLAT50) cost Rs 50-100 and pay for themselves. SAVE10 gives away about Rs 2,425 per order for only Rs 363 of extra value, so net revenue per order is about Rs 2,062 lower. Causation cannot be proven from this data |
| 9 | How long does delivery take? Does it differ by state? | Average delivery is 4.5 days in every state. Fastest (West Bengal) and slowest (Gujarat) differ by about 30 minutes |
| 10 | Do products with bigger discounts sell more units? | No. Units per product are 123 to 128 in every discount band, with no steady increase |

---

## Recommendations

1. **Review the SAVE10 percentage coupon.** It reduces net revenue per order. Consider a cap on the discount amount or a minimum order value.
2. **Add a minimum order value to flat-amount coupons**, so a Rs 100 discount can never produce a negative order total.
3. **Treat cancellations and returns as a company-wide issue.** The rate is about 5% each in every category and payment mode, so fixing one segment will not solve it.
4. **Do not expect discounts to raise volume.** Bigger discounts did not sell more units per product.
5. **Look into why customers aged 46+ spend about 3.3 times less per customer.** Fewer customers is not the reason: orders per customer are similar across groups, so the difference comes from lower order values.

---

## Limitations

- The data is synthetic, so patterns such as flat monthly revenue and uniform delivery times may not appear in real data.
- No cost or margin data exists, so findings are about **revenue, not profit**.
- Coupon findings show association, not causation.
- Delhi is split across three city labels, so city-level Delhi results are not reported.
- `Pincode` values do not match their cities, so no pincode analysis was done.

---

## Key DAX Measures

```
Total Revenue      = CALCULATE(SUM(sales[Total_Amount]), sales[Is_Revenue] = "Yes")
Delivered Orders   = CALCULATE(COUNTROWS(sales), sales[Order_Status] = "Delivered")
Avg Order Value    = DIVIDE([Total Revenue], [Delivered Orders])
Cancellation Rate  = DIVIDE(CALCULATE(COUNTROWS(sales), sales[Order_Status] = "Cancelled"), COUNTROWS(sales))
Return Rate        = DIVIDE(CALCULATE(COUNTROWS(sales), sales[Order_Status] = "Returned"), COUNTROWS(sales))
Revenue per Customer = DIVIDE([Total Revenue], DISTINCTCOUNT(customers[Customer_ID]))
Units per Product  = DIVIDE(CALCULATE(SUM(sales[Quantity]), sales[Order_Status] = "Delivered"), DISTINCTCOUNT(products[Product_ID]))
```

---

## Repository Structure

```
ecommerce-sales-analysis/
|-- README.md
|-- dashboard_excel.png
|-- ecommerce_analysis_excel.xlsx   (if file size allows)
```

---

## Next Steps

- [ ] Answer the same questions with **SQL** queries
- [ ] Repeat the analysis in **Python (Pandas)**
- [ ] Rebuild the dashboard in **Power BI**, with interactive filters

---

## Author

** Shivansh-yadav07 [Shivansh Yadav] ** - BS Applied AI and Data Science, IIT Jodhpur

LinkedIn: [www.linkedin.com/in/shivansh-yadav-b9b31530b]
