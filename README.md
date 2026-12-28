# Maven Fuzzy Factory: End-to-End BI Pipeline in Power BI

An e-commerce toy store keeps its website traffic, orders and refunds in separate tables. This project joins them into one analytical model and a four-page report that shows where shoppers drop out of the purchase journey, which channels and products pay off, and how the business performs against last year and against target.

![Home page](docs/images/10_home_page.png)

**Tools:** Power Query (M), Star Schema modeling, DAX, Calculation Groups, Field Parameters, Visual Calculations
**Data:** [Toy Store E-Commerce Database](https://mavenanalytics.io/data-playground) from Maven Analytics (March 2012 to March 19, 2015)

---

## Key findings

- **472,871 sessions produced 32,313 orders**, an overall conversion rate of **6.83%**, on **$1.94M** gross revenue (average order value about $60).
- **44.8% of sessions do not reach the products page.**
- **The biggest drop-off is between the product page and the cart (54.8%).** Only 94,953 of the 210,214 sessions that viewed a product went on to open the cart.
- **Paid Social converts at roughly half the rate of the other channels** (about 3.2% against 6.8% to 7.5%).
- Revenue grew every year: $129K in 2012 (March to December), $393K in 2013 and $1.08M in 2014.
- Through March 19, 2015, gross revenue was **$340,375.55**, up **104.3%** against January 1–March 19, 2014 ($166,646.21). Comparing the full calendar quarters gives 78.4%.

![Overview and Funnel](docs/images/11_overview.png)

---

## The report

| Page | What it answers |
|---|---|
| **Home** | Entry page with navigation to every page, plus the shopper journey behind the data. |
| **Overview & Funnel** | KPI cards, the seven-step conversion funnel, and a chart whose dimension (product, channel, device) and measure (revenue, profit, orders, conversion, AOV, refund rate) the viewer picks with Field Parameters. |
| **Time & Profit** | Trend with a running total and a 3-month moving average (Visual Calculations), revenue against target, and a matrix with Current, YTD, PY, YoY % and MoM % driven by a Calculation Group. |
| **Model & Lineage** | The data model and a short description of the Power Query, model and DAX layers. |

![Time and Profit](docs/images/12_time_profit.png)

---

## How it is built

### 1. Power Query
- The `FilePath` **parameter** drives the main file and folder sources. The generated `Sample file` helper also contains an absolute folder path, which must be updated when moving the project.
- Website sessions arrive as one file per year. The **Folder connector** combines them into a single `Fact_Sessions` table.
- The monthly targets arrive as one column per month. **Unpivot** turns them into a tidy table with one row per month and metric.
- The marketing **channel logic** is written in M: a session with no campaign source and no referrer is Direct, no campaign source with a referrer is Organic Search, and campaign traffic is Paid Search or Paid Social.
- `Dim_Channels` is a **reference** of the sessions query, so the channel list never has to be maintained by hand.
- Page URLs are mapped to a numbered **funnel step**.

![Channel logic in M](docs/images/06_channel_logic_m.png)

### 2. Data model
A star schema with chained fact tables: **14 tables and 9 relationships**, all one-to-many with single-direction filtering.

`Dim_Date` and `Dim_Channels` feed `Fact_Sessions`, which feeds `Fact_Orders`, then `Fact_Order_Items`, then `Fact_Refunds`. `Dim_Products` feeds the order items, `Dim_Funnel` feeds `Fact_Pageviews`, and `Dim_Date` also feeds `Fact_Targets`. Refunds are counted in the period of the original order.

![Data model](docs/images/08_data_model.png)

### 3. DAX
- **Base measures** such as Gross Revenue, Net Revenue, Total Profit, Total Orders, Conversion Rate %, AOV and Refund Rate % (see [`dax/_Measures.dax`](dax/_Measures.dax)).
- **Calculation Group** for time intelligence (Current, YTD, PY, YoY %, MoM %) so every measure gets time comparisons without extra code. Prior-year comparisons stop at the last date in the data, so the partial year 2015 is compared with the same months of 2014.
- **Field Parameters** that let viewers switch dimension and measure without leaving the page.
- **Visual Calculations** for the running total and the moving average.
- **Funnel measures**: sessions per step, step conversion and drop-off.

![Visual Calculations](docs/images/09_visual_calculations.png)

---

## Code export and verification

The files in `powerquery/` contain one M expression per query, including the parameter and generated helper queries. The files in `dax/` contain one calculated table or calculation group per file. `_Measures.dax` contains the measures from the _Measures table. The automatically generated date tables are included. Visual calculations are in a separate file named for their visual ID.

Expressions were extracted from `powerbi/pbip_export.zip` without changing their logic. TMDL indentation and delimiters were removed for the code files. DAX files are reference definitions for the corresponding Power BI objects. Calculation items and visual calculations are labeled with comments. Model properties such as column settings and measure format strings remain in the project export.

The local source CSVs were checked against the figures above. Gross revenue totals $1,938,509.75 across 32,313 orders. The funnel has 472,871 landing sessions, 261,231 products-page sessions, 210,214 product-page sessions, and 94,953 cart sessions. Channel conversion rates are 6.82% for Paid Search, 7.15% for Direct, 7.51% for Organic Search, and 3.21% for Paid Social.

The model has 14 project tables and 9 relationships excluding Power BI's automatically generated date tables and their 8 relationships.

## Run it yourself

1. Download the Toy Store E-Commerce Database from Maven Analytics and put the six CSV files in `data/raw/`.
2. Run `python scripts/prepare_data.py`. It splits the sessions file by year and builds the targets file in `data/source/`.
3. Open `powerbi/MavenFuzzyFactory.pbix` and set the `FilePath` parameter (Transform data, then Manage Parameters) to your `data/source/` folder, including the trailing path separator. Update the absolute path in the `Sample file` helper query to the `data/source/sessions/` folder as well.
4. Refresh.

**A note on the targets:** the dataset has no targets, so they are synthetic: actual monthly revenue times 1.08 and actual monthly orders times 1.05. They show how target tracking is built, not real planning figures.

## Repository

```
data/        raw and prepared source files (not included, see above)
scripts/     prepare_data.py
powerquery/  M code of every query
dax/         DAX measures, calculation group and tables
powerbi/     the report (.pbix) and Power BI project export (.zip)
docs/        screenshots and the business questions with KPI definitions
```

The business questions and KPI definitions that guided the build are in [`docs/business_questions_kpis.md`](docs/business_questions_kpis.md).

## Author

**Ahmed Adel**, Data Analyst
[LinkedIn](https://www.linkedin.com/in/ahmed-adel-47928b260) · [GitHub](https://github.com/ahmedadel25112003-maker)
