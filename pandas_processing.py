python
import pandas as pd
import numpy as np

def process_banking_data(file_path):
    print("Initializing banking data pipeline...")
    
    # 1. Load the generated dataset (simulating DB output export)
    try:
        df = pd.read_csv(file_path)
    except FileNotFoundError:
        # Creating a dummy DataFrame if file doesn't exist for demonstration
        data = {
            'customer_id':,
            'credit_score': [580, 720, 520, np.nan],
            'current_balance': [15000.50, 450.00, 24000.00, 1200.00],
            'risk_status': ['High Risk', 'Stable', 'Inactive / Critical', 'High Risk']
        }
        df = pd.DataFrame(data)

    # 2. Data Cleaning: Fill missing credit scores with the median value (Mathematical approach)
    median_score = df['credit_score'].median()
    df['credit_score'] = df['credit_score'].fillna(median_score)

    # 3. Data Transformation: Filter out low-balance safe records
    # We focus on accounts holding significant debt/balance (> 1000)
    filtered_risk_df = df[(df['current_balance'] > 1000) & (df['risk_status'] != 'Stable')]

    # 4. Aggregation & Analytics
    summary_report = filtered_risk_df.groupby('risk_status').agg(
        total_risk_exposure=('current_balance', 'sum'),
        average_credit_score=('credit_score', 'mean'),
        impacted_clients_count=('customer_id', 'count')
    ).reset_index()

    # 5. Output Results
    print("\n--- RISK MANAGEMENT REPORT ---")
    print(summary_report)
    
    return summary_report

if __name__ == "__main__":
    process_banking_data("high_risk_cu
