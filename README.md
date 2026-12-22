# Sales Performance of a FMCG store by SQL Queries

This SQL analysis explores sales performance, monthly revenue trends, and revenue contribution across 11 product categories.

* **Revenue Trends:** Monthly revenue fluctuated throughout the analysis period. May 2018 recorded a significant apparent decline of approximately 69.94% compared with April, primarily reflecting incomplete data coverage through May 9 rather than a confirmed full-month decline.
* **Month-to-Date Analysis:** A comparable MTD framework was developed to evaluate revenue performance across the first nine days of each month, reducing bias caused by incomplete reporting periods.
* **Category Contribution:** Revenue was segmented across 11 product categories to examine their relative contributions to monthly sales and track changes in category revenue share over time.
* **Data Quality:** Identified missing sales dates and implemented validation checks for NULL values, invalid date formats, and revenue contribution percentages.
* **Analytical Approach:** Applied SQL joins, aggregations, Common Table Expressions (CTEs), and window functions to transform transactional data into business-oriented metrics.

---

## 1. Sales Performance & Revenue Trends

* **Stable Revenue Performance:** Revenue remained relatively stable throughout the first four months of 2018, with no major fluctuations.
* **Highest Revenue:** March recorded the highest revenue at 1,032,200,775, supported by 31 selling days.
* **Lowest Revenue:** February generated the lowest revenue at 929,204,217, with only 28 selling days.

**Business Interpretation:** Differences in monthly revenue may be partially explained by the number of selling days, highlighting the importance of considering calendar effects when evaluating sales performance.

---

## 2. Month-to-Date (MTD) Revenue Analysis

* **May MTD Revenue:** As of May 9, 2018, revenue reached 299,832,435.92.
* **Stable MTD Growth:** May's MTD revenue was only 0.14% lower than the comparable period in April.
* **Analytical Finding:** An initial MoM analysis suggested a significant revenue decline of approximately 69.94% in May. However, further investigation revealed that May's dataset only covered transactions through May 9.

**Business Interpretation:** Comparing equivalent reporting periods provides a more reliable assessment of sales performance than comparing incomplete and complete months.

---

## 3. Revenue Contribution by Product Category

* **Diversified Revenue Mix:** Revenue contributions remained relatively stable across 11 product categories throughout the analysis period.
* **Top-Contributing Categories:** Confections, Meat, and Poultry consistently ranked among the leading revenue contributors, each accounting for more than 10% of total revenue.
* **Limited Category Concentration:** Revenue was distributed across multiple product categories rather than being dominated by a single category.

**Business Interpretation:** This diversified revenue composition suggests that the store is not excessively dependent on one product category, potentially reducing category-specific revenue concentration risk.

---

## 4. Data Quality & Analytical Thinking

* **Missing Sales Dates:** Identified 67,526 records, representing approximately 1% of the dataset, with missing or invalid SalesDate values.
* **Potential Root Cause:** Further investigation revealed whitespace characters in affected date fields, suggesting a possible data-entry or data-import issue.
* **Data Validation:** Implemented SQL-based checks to identify missing dates, invalid formats, and inconsistencies in revenue aggregation.
* **Analytical Decision:** Recognized that incomplete reporting periods and missing date values could distort revenue trends and lead to misleading business conclusions.

**Improved Analysis:** Applied date validation and comparable MTD reporting windows to improve the reliability of revenue performance analysis.

---

## 💡 Overall Business Takeaway

The analysis indicates that the store maintained relatively stable revenue performance and a diversified product category mix during the first months of 2018.

Although the initial MoM analysis suggested a substantial revenue decline in May, adjusting for incomplete reporting periods revealed that May's MTD performance was nearly unchanged compared with April.

More importantly, the project demonstrates how data quality validation, appropriate KPI definitions, and business-context awareness are essential for transforming raw transactional data into reliable and actionable insights.

---

## Data schema

<img src='database/Schema.png' width=800>
