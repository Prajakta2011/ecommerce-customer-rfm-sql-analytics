# 🛒 E-Commerce Customer Behavior & RFM Segmentation Analytics

[![SQL](https://img.shields.io/badge/SQL-Advanced%20CTEs%20%26%20Window%20Functions-blue.svg)](https://www.postgresql.org/)
[![Python](https://img.shields.io/badge/Python-3.10%2B-green.svg)](https://www.python.org/)
[![Power BI](https://img.shields.io/badge/Power%20BI-DAX%20%26%20Star%20Schema-yellow.svg)](https://powerbi.microsoft.com/)
[![License](https://img.shields.io/badge/License-MIT-lightgrey.svg)](LICENSE)

An end-to-end analytical project analyzing **100,000+ transaction records** to perform **Recency, Frequency, Monetary (RFM)** customer segmentation, Month-over-Month Cohort Retention analysis, and executive KPI reporting.

---

## 📌 Business Problem & Analytical Objectives

1. **Customer Value Discovery:** Identify high-value "Champion" and "Loyal" customer cohorts driving 70%+ of gross merchandise value (GMV).
2. **Churn Prevention:** Detect "At-Risk" and "Need Attention" customers before complete churn occurs.
3. **Cohort Retention:** Measure 12-month retention rates across acquisition months to assess marketing campaign efficacy.
4. **Performance Tuning:** Optimize analytics queries with indexing and materialized views, cutting execution runtime by **~45%**.

---

## 🏛️ Analytical Architecture & Workflow

```mermaid
flowchart TD
    A[Raw Transaction Records<br/>PostgreSQL / Athena / CSV] --> B[SQL CTEs & Window Functions<br/>Recency, Frequency, Monetary Aggregation]
    B --> C[Quintile Ranking NTILE 5<br/>R_Score, F_Score, M_Score 1-5]
    C --> D[Behavioral Segment Rules<br/>Champions, Loyal, At-Risk, Churned]
    D --> E[(Materialized Views<br/>mv_customer_rfm_summary)]
    E --> F[Power BI Interactive Dashboard<br/>DAX YoY Growth, AOV, Treemaps]
    E --> G[Python Analytics Pipeline<br/>Pandas, NumPy, Statistical Summaries]
```

---

## 📊 Executive Customer Segments & Retention Metrics

| Customer Segment | Criteria (R / F / M) | Business Strategy & Recommended Action |
| :--- | :---: | :--- |
| 🥇 **Champions** | $R \ge 4, F \ge 4, M \ge 4$ | VIP rewards, early product access, brand advocacy programs |
| 🥈 **Loyal Customers** | $R \ge 3, F \ge 3, M \ge 3$ | Upsell higher margin products, loyalty tier promotions |
| ⚠️ **At-Risk (High Value)** | $R \le 2, F \ge 3, M \ge 3$ | Personalized win-back discounts, dedicated retention emails |
| 📈 **New Customers** | $R \ge 4, F \le 2$ | Onboarding sequences, second-purchase incentives |
| 💤 **Hibernating / Churned** | $R \le 2, F \le 2, M \le 2$ | Automated reactivation email drip campaigns |

---

## 📁 Repository Structure

```
ecommerce-customer-rfm-sql-analytics/
├── data/
│   ├── sample_transactions.csv        # 1,000+ realistic transaction records
│   ├── rfm_scored_customers.csv       # Scored customer records (R, F, M scores)
│   └── rfm_segment_summary.csv        # Executive summary metrics by cohort
├── sql/
│   ├── rfm_customer_segmentation.sql  # Core CTEs & NTILE scoring logic
│   ├── cohort_retention_analysis.sql  # MoM cohort retention & revenue analysis
│   └── optimized_views.sql            # Materialized views & stored procedures
├── python/
│   └── rfm_analytics_pipeline.py      # Automated Python RFM scoring pipeline
├── dashboards/
│   └── power_bi_data_model_guide.md   # Star-Schema architecture & DAX formulas
└── README.md
```

---

## 🚀 How to Run Locally

### 1. Run the SQL Pipeline
Execute the scripts in PostgreSQL, MySQL, or AWS Athena:
```sql
\i sql/rfm_customer_segmentation.sql
\i sql/cohort_retention_analysis.sql
\i sql/optimized_views.sql
```

### 2. Run the Python Pipeline
```bash
python python/rfm_analytics_pipeline.py
```

---

## 👤 Author
**Prajakta Pandurang Masal**  
Pune, India | [LinkedIn](https://www.linkedin.com/in/prajakta-masal-977931211/) | [GitHub](https://github.com/Prajakta2011)
