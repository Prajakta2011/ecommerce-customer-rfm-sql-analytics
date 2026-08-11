import os
import pandas as pd
import numpy as np

def run_rfm_analysis(csv_path):
    print("=" * 60)
    print("E-COMMERCE RFM CUSTOMER SEGMENTATION ANALYTICS PIPELINE")
    print("Author: Prajakta Pandurang Masal")
    print("=" * 60)
    
    if not os.path.exists(csv_path):
        print(f"Data file not found at: {csv_path}")
        return

    df = pd.read_csv(csv_path)
    df['transaction_date'] = pd.to_datetime(df['transaction_date'])
    
    print(f"\nLoaded {len(df):,} transactions across {df['customer_id'].nunique():,} unique customers.")
    print(f"Date Range: {df['transaction_date'].min().date()} to {df['transaction_date'].max().date()}")
    print(f"Total Sales Volume: ${df['order_amount'].sum():,.2f}")

    # Snapshot date: 1 day after latest transaction
    snapshot_date = df['transaction_date'].max() + pd.Timedelta(days=1)

    # 1. RFM Metrics
    rfm = df.groupby('customer_id').agg({
        'transaction_date': lambda x: (snapshot_date - x.max()).days,
        'transaction_id': 'count',
        'order_amount': 'sum'
    }).reset_index()

    rfm.columns = ['customer_id', 'recency_days', 'frequency', 'monetary_value']
    rfm['avg_order_value'] = rfm['monetary_value'] / rfm['frequency']

    # 2. Quintile Scoring (1 to 5)
    rfm['r_score'] = pd.qcut(rfm['recency_days'], q=5, labels=[5, 4, 3, 2, 1]).astype(int)
    rfm['f_score'] = pd.qcut(rfm['frequency'].rank(method='first'), q=5, labels=[1, 2, 3, 4, 5]).astype(int)
    rfm['m_score'] = pd.qcut(rfm['monetary_value'], q=5, labels=[1, 2, 3, 4, 5]).astype(int)

    # 3. Behavioral Segment Mapping
    def assign_segment(row):
        r, f, m = row['r_score'], row['f_score'], row['m_score']
        if r >= 4 and f >= 4 and m >= 4:
            return 'Champions'
        elif r >= 3 and f >= 3 and m >= 3:
            return 'Loyal Customers'
        elif r >= 4 and f <= 2:
            return 'New / Recent Customers'
        elif r >= 3 and f <= 3 and m >= 3:
            return 'Potential Loyalists'
        elif r <= 2 and f >= 3 and m >= 3:
            return 'At-Risk (High Value)'
        elif r <= 2 and f >= 2:
            return 'Need Attention'
        elif r <= 2 and f <= 2 and m <= 2:
            return 'Hibernating / Churned'
        else:
            return 'Promising / General'

    rfm['customer_segment'] = rfm.apply(assign_segment, axis=1)

    # 4. Summary Table
    segment_summary = rfm.groupby('customer_segment').agg({
        'customer_id': 'count',
        'recency_days': 'mean',
        'frequency': 'mean',
        'monetary_value': ['mean', 'sum']
    }).round(2)

    segment_summary.columns = ['Customer Count', 'Avg Recency (Days)', 'Avg Frequency', 'Avg Spend ($)', 'Total Revenue ($)']
    segment_summary['Revenue Share (%)'] = (segment_summary['Total Revenue ($)'] * 100 / rfm['monetary_value'].sum()).round(2)
    segment_summary = segment_summary.sort_values(by='Total Revenue ($)', ascending=False)

    print("\n" + "=" * 60)
    print("EXECUTIVE CUSTOMER SEGMENT BREAKDOWN")
    print("=" * 60)
    print(segment_summary.to_string())

    # Export to CSV
    output_dir = os.path.dirname(csv_path)
    rfm_output = os.path.join(output_dir, "rfm_scored_customers.csv")
    summary_output = os.path.join(output_dir, "rfm_segment_summary.csv")
    
    rfm.to_csv(rfm_output, index=False)
    segment_summary.to_csv(summary_output)
    print(f"\nExported scored records to: {rfm_output}")
    print(f"Exported executive summary to: {summary_output}")

if __name__ == "__main__":
    base = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    data_file = os.path.join(base, "data", "sample_transactions.csv")
    run_rfm_analysis(data_file)
