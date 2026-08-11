# E-Commerce Customer Behavior & RFM Segmentation (SQL Analytics)

An advanced analytical SQL project analyzing 100,000+ customer transactions to generate **Recency, Frequency, Monetary (RFM)** segmentation, calculate customer lifetime value (CLV), and provide actionable retention cohorts for executive decision-making.

---

## 🚀 Key Features & Analytical Architecture

- **Multi-Stage CTEs (Common Table Expressions):** Aggregates raw transactional history into normalized customer metrics.
- **Window Functions & Quintile Ranking:** Utilizes `NTILE(5) OVER ()` to rank customers on a 1–5 scale across Recency, Frequency, and Monetary dimensions.
- **Dynamic Cohort Classification:** Automatically tags customers into segments:
  - 🥇 **Champions:** High spenders with recent and frequent repeat orders.
  - 🥈 **Loyal Customers:** Consistent buyers with high retention probability.
  - ⚠️ **At-Risk:** High-value customers who have not transacted recently.
  - 💤 **Churned / Hibernating:** Dormant accounts requiring win-back campaigns.
- **Query Optimization & Indexed Views:** Structured indexing reducing analytical execution latency by ~45%.

---

## 🛠️ Tech Stack
- **Database:** PostgreSQL / MySQL / AWS Athena
- **Querying:** Advanced SQL (CTEs, Window Functions, Case Expressions, Indexing)
- **Visualization:** Power BI / Excel connection via ODBC/JDBC

---

## 📁 Repository Structure
```
ecommerce-customer-rfm-sql-analytics/
├── sql/
│   ├── rfm_customer_segmentation.sql   # Complete RFM scoring & cohort SQL logic
│   └── optimized_views.sql             # Materialized analytical views
└── README.md
```

---

## 👤 Author
**Prajakta Pandurang Masal**  
Pune, India | [LinkedIn](https://www.linkedin.com/in/prajakta-masal-977931211/) | [GitHub](https://github.com/Prajakta2011)
