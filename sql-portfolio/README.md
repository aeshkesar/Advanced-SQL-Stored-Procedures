# 📊 Advanced SQL Stored Procedures — Portfolio

**Author:** Aeshita Kesarwani  
**GitHub:** [github.com/aeshkesar](https://github.com/aeshkesar)  
**Focus Areas:** Sales Analytics · Business Intelligence · Performance Optimization

---

## 🗂️ Repository Structure

```
sql-portfolio/
├── sql_server/
│   ├── sp_sales_summary.sql          # Monthly KPI report with YoY comparison
│   ├── sp_customer_segmentation.sql  # RFM-based customer segmentation
│   ├── sp_inventory_alert.sql        # Low-stock detection with thresholds
│   └── sp_executive_dashboard.sql    # Multi-metric executive snapshot
├── postgresql/
│   ├── fn_cohort_retention.sql       # Weekly cohort retention analysis
│   └── fn_running_totals.sql         # Running totals with window functions
├── sample_data/
│   ├── create_tables.sql             # Schema setup
│   └── seed_data.sql                 # Sample data to test all procedures
├── docs/
│   └── schema_diagram.md             # ER diagram and table relationships
└── README.md
```

---

## 🚀 Stored Procedures Overview

### SQL Server

| Procedure | Description | Key Techniques |
|---|---|---|
| `sp_sales_summary` | Monthly sales KPIs with YoY % change | CTE, LAG(), window functions |
| `sp_customer_segmentation` | RFM scoring (Recency, Frequency, Monetary) | NTILE, CASE, temp tables |
| `sp_inventory_alert` | Flags low-stock SKUs with reorder suggestion | Dynamic thresholds, error handling |
| `sp_executive_dashboard` | Single-call multi-metric snapshot | Multiple CTEs, parameterized output |

### PostgreSQL

| Function | Description | Key Techniques |
|---|---|---|
| `fn_cohort_retention` | Weekly cohort retention % | DATE_TRUNC, self-join, FILTER |
| `fn_running_totals` | Running revenue totals by region | SUM() OVER, PARTITION BY |

---

## ⚙️ How to Run

### SQL Server
```sql
-- 1. Run schema setup
-- sample_data/create_tables.sql

-- 2. Load sample data
-- sample_data/seed_data.sql

-- 3. Execute any stored procedure
EXEC sp_sales_summary @StartDate = '2024-01-01', @EndDate = '2024-12-31';
```

### PostgreSQL
```sql
-- 1. Run schema + seed
\i sample_data/create_tables.sql
\i sample_data/seed_data.sql

-- 2. Call a function
SELECT * FROM fn_cohort_retention('2024-01-01', '2024-12-31');
```

---

## 💡 Technical Highlights

- ✅ **Window Functions** — ROW_NUMBER, RANK, LAG, LEAD, NTILE, SUM OVER
- ✅ **CTEs** — Readable, modular query design
- ✅ **Error Handling** — TRY/CATCH with meaningful error messages
- ✅ **Parameterized Inputs** — Flexible date ranges and thresholds
- ✅ **Performance** — Avoids cursors; uses set-based logic on large datasets
- ✅ **Temp Tables** — For multi-step aggregations
- ✅ **Dynamic SQL** — Where needed for flexible filtering

---

## 📌 Related Projects

- 🔗 [Power BI Dashboards](https://github.com/aeshkesar) — Built on top of these SQL layers
- 🔗 [Portfolio Website](https://github.com/aeshkesar)

---

*Open to Data Analyst / BI Analyst / MIS roles — feel free to connect on [LinkedIn](https://linkedin.com/in/aeshkesar)*
