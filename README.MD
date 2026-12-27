# Retail Sales & Profitability Analytics Dashboard

## 1. Business Context & Problem Statement

A U.S. retail superstore operates across four regions (West, East, Central, South) and three product categories (Technology, Furniture, Office Supplies). While overall revenue grew consistently over a four-year period (2014–2017), management lacked clear visibility into why profit margins fluctuated and which regions, product sub-categories, and discounting practices were eroding net profitability.

**Objective:** Clean and audit transactional sales data in MySQL, identify the root causes of profit leakage, build an interactive two-page Power BI dashboard, and deliver actionable business recommendations.

---

## 2. Dataset & Tech Stack

- **Dataset:** [Sample Superstore Dataset (Kaggle)](https://www.kaggle.com/datasets/vivek468/superstore-dataset-final) — 9,994 raw transaction line items covering **January 3, 2014 – December 30, 2017** (21 columns).
- **Database & Analysis:** MySQL 8.0 (MySQL Workbench) — schema design, data quality audit, deduplication via window functions, exploratory business analysis.
- **BI & Visualization:** Power BI Desktop — data modeling (dedicated `Calendar` table, `1:*` relationship), DAX measures (KPIs & Time Intelligence), conditional formatting, interactive cross-filtering.
- **Initial Audit:** Microsoft Excel (CSV structure, encoding, and column count verification).

---

## 3. Data Preparation & Quality Audit (SQL)

All raw data was preserved intact in the `orders` table (`01_table_setup.sql`). A diagnostic audit (`02_data_cleaning.sql`) checked for `NULL`/empty values, business duplicates, logical anomalies (`ship_date < order_date`, non-positive sales/quantities, out-of-range discounts), category typos, and whitespace issues.

**Issues Identified & Resolved in the `orders_clean` SQL View:**

1. **Exact Business Duplicate:** Identified 1 duplicate line item within multi-item order `US-2014-150119` (same customer, product, dates, sales, quantity, discount, and profit across different `row_id`s). Removed using `ROW_NUMBER() OVER (PARTITION BY ... ORDER BY row_id)`, reducing the dataset from **9,994** to **9,993** valid line items.
2. **Leading/Trailing Whitespace:** Detected 16 records with extra whitespace in `product_name` using `CHAR_LENGTH()` comparison (avoiding MySQL `PAD SPACE` collation blind spots). Standardized with `TRIM(product_name)`.
3. **Feature Engineering:** Added `shipping_days` (`DATEDIFF(ship_date, order_date)`) for operational tracking.
4. **Data Integrity Confirmed:** Zero missing values in key columns, zero invalid shipping dates, and zero inconsistent category labels.

---

## 4. Data Modeling & DAX (Power BI)

- **Star-Style Date Modeling:** Created a continuous DAX `Calendar` table (`2014-01-01` to `2017-12-31`), marked it as an official Date Table, and connected `Calendar[Date]` → `orders_clean[order_date]` (`1:*`, single-direction filter) to enable accurate Time Intelligence calculations.
- **Explicit Measures (`_Measures`):** Built 11 reusable DAX measures including `Total Sales`, `Total Profit`, `Profit Margin %` (ratio of sums via `DIVIDE`), `Total Orders` (`DISTINCTCOUNT` to respect line-item grain), `AOV`, `Avg Discount %`, `Avg Shipping Days`, and YoY metrics (`Sales LY`, `YoY Sales Growth %`, `Profit LY`, `YoY Profit Growth %` via `CALCULATE` + `SAMEPERIODLASTYEAR`).
- **Discount Segmentation:** Created a sorted `Discount Bucket` calculated column (`0%`, `1%–20%`, `21%–40%`, `Over 40%`) to visualize the profitability threshold.
- **Validation:** Reconciled Power BI annual totals (`Total Orders`, `Total Sales`, `Total Profit`, `Profit Margin %`, `YoY Growth %`) against MySQL query outputs to ensure 100% numeric accuracy.

---

## 5. Dashboard Preview

### Page 1: Executive Overview

High-level KPI tracking, multi-year sales/profit trend, monthly seasonality, regional comparison, and customer segment breakdown.
![Executive Overview Dashboard](assets/dashboard_page1_overview.png)

### Page 2: Profitability & Discount Impact Analysis

Diagnostic deep dive isolating loss-making sub-categories, the 20% discount break-even threshold, unprofitable states, and the top 10 loss-generating SKUs.
![Profitability & Discounts Dashboard](assets/dashboard_page2_profitability.png)

---

## 6. Key Findings

### Overall Business Performance (2014–2017)

| Metric                        |     Value     |
| :---------------------------- | :-----------: |
| **Total Sales**               | $2,296,919.49 |
| **Total Profit**              |  $286,409.08  |
| **Profit Margin**             |    12.47%     |
| **Total Orders**              |     5,009     |
| **Unique Customers**          |      793      |
| **Average Order Value (AOV)** |    $458.56    |
| **Average Shipping Time**     |   3.96 days   |

### Core Analytical Insights

1. **The 20% Discount Break-Even Threshold (Primary Profit Leak):**
   - Orders with **0% discount** generate **$320.99K** profit (**29.51%** margin); orders with **1%–20% discount** remain profitable at **$100.79K** (**11.91%** margin).
   - Discounts **above 20%** consistently destroy profit: **21%–40%** loses **-$35.81K** (**-15.31%** margin), and **Over 40%** loses **-$99.56K** (**-77.40%** margin).
   - Just **13.9%** of line items (1,392 of 9,993) discounted above 20% wiped out **$135.36K** — **32.1%** of all profit earned on healthy transactions.
2. **Severe Revenue Seasonality & November Margin Compression:**
   - Three peak months (**September, November, December**) generate **$985.40K** (**42.9%** of total revenue), whereas January and February combined account for only **6.7%**.
   - **November** leads in sales (**$352.46K**) but suffers one of the lowest margins (**10.06%**), delivering less profit (**$35.47K**) than December (**$43.37K**, 13.33%) and September (**$36.86K**, 11.98%).
3. **Sub-Category Polarization:**
   - Three sub-categories operate at a net loss: **Tables (-$17.73K, -8.56% margin, 26.13% avg discount)**, **Bookcases (-$3.47K)**, and **Supplies (-$1.19K)**. **Machines** barely break even (**$3.38K** profit on **$189.24K** sales, **1.79%** margin) due to a **30.61%** average discount.
   - Conversely, **Copiers ($55.62K)**, **Phones ($44.52K)**, and **Accessories ($41.94K)** drive **49.6%** (**$142.07K**) of total company profit.
4. **Regional & State-Level Loss Concentration:**
   - **Central** generates **$109.52K** more sales than **South** ($501.24K vs. $391.72K) but **$7.04K** less profit ($39.71K vs. $46.75K) because its average discount (**24.04%**) is more than double that of **West** (**10.93%**).
   - Exactly **10 states** are net unprofitable, losing **-$98.23K** combined; every single one has an average discount **above 28%** (ranging from 28.35% to 39.00%). Four states (**Texas, Ohio, Pennsylvania, Illinois**) account for **72.1%** (**-$70.86K**) of state-level losses.
5. **Product-Level Pricing Anomalies:**
   - Just **10 SKUs** (40 line items total) account for **-$29.46K** in losses.
   - Notably, _Martin Yale Chadless Opener Electric Letter Opener_ lost **-$1,299.18** at only a **10%** average discount — single-handedly pushing the entire `Supplies` sub-category into a net loss, pointing to a unit-cost or base-pricing issue rather than over-discounting.

---

## 7. Actionable Business Recommendations

1. **Enforce a Hard 20% Discount Cap:** Implement automated POS/CRM approval gates requiring management sign-off for any discount above 20%. Eliminating or capping deep discounts in the >20% tier directly addresses up to **$135.36K** in historical profit erosion.
2. **Audit Regional Pricing in Top 4 Loss-Making States:** Immediately review promotional policies in **Texas, Ohio, Pennsylvania, and Illinois** (average discounts of 32.5%–39.0%). Aligning discount discipline closer to West/East benchmarks could recover over **$70K** in net profit.
3. **Restructure Furniture (`Tables`, `Bookcases`) & High-Ticket `Machines`:** Stop deep discounting (40%–53%) on bulky conference tables and 3D/laser printers. Renegotiate supplier terms, introduce minimum-margin bundles, or delist chronically unprofitable SKUs such as _Cubify CubeX 3D Printer_ models.
4. **Fix Base Pricing on `Supplies` Outliers:** Audit supplier cost and list price for _Martin Yale Chadless Opener Electric Letter Opener_ (unprofitable even at 10% discount).
5. **Optimize Q4 Promotions & Off-Season Demand:** Replace blanket deep discounts in **November** with value-add bundles (e.g., pairing high-margin `Accessories` or `Paper` with `Phones`/`Binders`), and target the highest-margin **Home Office** segment (**14.05%** margin, **$472.36** AOV) during January–February troughs.

---

## 8. Repository Structure

```text
sales-analytics-dashboard/
├── assets/
│   ├── dashboard_page1_overview.png
│   └── dashboard_page2_profitability.png
├── data/
│   ├── raw/
│   │   └── superstore_sales.csv
│   └── processed/
├── powerbi/
│   └── sales_dashboard.pbix
├── sql/
│   ├── 01_table_setup.sql
│   ├── 02_data_cleaning.sql
│   └── 03_exploratory_analysis.sql
└── README.md
```
