# Power BI Data Model & DAX Formulas Guide

This guide outlines the star-schema data architecture and custom DAX measures used for the **E-Commerce Customer Behavior & RFM Analytics Dashboard**.

---

## 🏛️ 1. Dimensional Star Schema Architecture

```
         +-----------------------+
         |      Dim_Customer     |
         +-----------------------+
         | CustomerID (PK)       |
         | CustomerSegment       |
         | R_Score, F_Score...   |
         +-----------+-----------+
                     | 1
                     |
                     | *
         +-----------v-----------+          +-----------------------+
         |   Fact_Transactions   | -------> |       Dim_Date        |
         +-----------------------+ *      1 +-----------------------+
         | TransactionID (PK)    |          | Date (PK)             |
         | CustomerID (FK)       |          | Month, Quarter, Year  |
         | TransactionDate (FK)  |          | IsWeekend, FiscalYear |
         | CategoryID (FK)       |          +-----------------------+
         | OrderAmount           |
         +-----------+-----------+
                     | *
                     |
                     | 1
         +-----------v-----------+
         |     Dim_Category      |
         +-----------------------+
         | CategoryID (PK)       |
         | CategoryName          |
         +-----------------------+
```

---

## 📐 2. Key DAX Measures

### A. Total Sales Revenue
```dax
Total Revenue = SUM(Fact_Transactions[OrderAmount])
```

### B. Total Transaction Count
```dax
Total Orders = COUNTROWS(Fact_Transactions)
```

### C. Average Order Value (AOV)
```dax
Average Order Value = DIVIDE([Total Revenue], [Total Orders], 0)
```

### D. Year-over-Year (YoY) Sales Growth %
```dax
YoY Revenue Growth % = 
VAR PrevYearRevenue = CALCULATE([Total Revenue], SAMEPERIODLASTYEAR(Dim_Date[Date]))
RETURN
    DIVIDE([Total Revenue] - PrevYearRevenue, PrevYearRevenue, 0)
```

### E. Champions Revenue Contribution %
```dax
Champions Revenue % = 
VAR ChampionsRev = CALCULATE([Total Revenue], Dim_Customer[CustomerSegment] = "Champions")
VAR TotalRev = CALCULATE([Total Revenue], ALL(Dim_Customer))
RETURN
    DIVIDE(ChampionsRev, TotalRev, 0)
```

---

## 📊 3. Recommended Visualizations
1. **RFM Treemap:** Visualizing customer count and revenue distribution by RFM Segment.
2. **Monthly Sales Trend Line:** Demonstrating seasonal velocity and YoY comparisons.
3. **Scatter Plot (Recency vs. Monetary):** Highlighting high-value at-risk accounts requiring targeted retention outreach.
