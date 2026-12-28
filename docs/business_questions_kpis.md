# Business Questions and KPIs: Maven Fuzzy Factory (Toy Store E-Commerce)

Data period: March 2012 to March 2015. Note: 2015 is a partial year, so YTD/YoY for 2015 only covers Jan to Mar.

## Business context
An e-commerce toy store has website traffic, orders and refunds spread across separate tables with no unified view. Goal: one analytical model that tracks the customer journey from first visit to purchase or refund, and lets management compare time periods, channels and products dynamically.

## 1. Business Questions

### A. Conversion Funnel
- Q1. At which step do we lose the most visitors: landing page, products page, product page, cart, shipping, billing, order confirmation?
- Q2. How does the funnel differ by device (mobile vs desktop)?

### B. Traffic and Channels
- Q3. Which channel (paid search, organic, social, direct) brings the most revenue and profit, not just sessions?
- Q4. Which channels convert best, and which have the highest revenue per session?

### C. Products and Refunds
- Q5. Which products grow fastest and contribute the most revenue and profit?
- Q6. Which products have a high Refund Rate and need a quality review?

### D. Time Intelligence
- Q7. How are revenue, orders and profit moving versus last year (YoY) and last month (MoM)?
- Q8. How is Actual performing against Target month by month?

## 2. KPIs and calculation logic

| Group | KPI | Logic | Source |
|---|---|---|---|
| Sales | Gross Revenue | SUM of price_usd | orders |
| Sales | Total Refunded Amount | SUM of refund_amount_usd | order_item_refunds |
| Sales | Net Revenue | Gross Revenue minus Total Refunded Amount | calculated |
| Profitability | COGS | SUM of cogs_usd | orders |
| Profitability | Total Profit | Net Revenue minus COGS | calculated |
| Profitability | Profit Margin % | Total Profit / Net Revenue | calculated |
| Customer behavior | Total Sessions | DISTINCTCOUNT of website_session_id | website_sessions |
| Customer behavior | Total Orders | DISTINCTCOUNT of order_id | orders |
| Customer behavior | Conversion Rate % | Total Orders / Total Sessions | calculated |
| Customer behavior | AOV | Gross Revenue / Total Orders | calculated |
| Customer behavior | Revenue per Session | Gross Revenue / Total Sessions | calculated |
| Quality | Refund Rate % | Refunded order items / Total order items sold | order_item_refunds, order_items |
| Funnel | Sessions per funnel step | Distinct sessions that viewed each page URL | website_pageviews |
| Funnel | Step conversion % | Sessions at step / sessions at previous step | calculated |
| Time (Calculation Group) | Current, YTD, PY, YoY %, MoM % | Applied to any measure above | Dim_Date |
| Target | Actual vs Target % | Actual / Target | targets (unpivoted) |

## 3. Assumptions to confirm
- Profit is calculated after refunds. Refunded items are assumed to still carry their COGS.
- Refund Rate is calculated at order-item level.
- Channel logic (built in Power Query, phase 5):
  - utm_source empty and http_referer empty: Direct
  - utm_source empty and http_referer present: Organic Search
  - otherwise: paid channel built from utm_source and utm_campaign
- Targets are synthetic: actual monthly value x 1.08 (revenue) and x 1.05 (orders).
