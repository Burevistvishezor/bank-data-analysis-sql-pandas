sql
-- SQL Script: Analyzing Customer Activity and Credit Balances using CTEs
-- Target: Identify inactive high-risk banking clients

WITH CustomerRawTransactions AS (
    -- 1. First CTE: Aggregate monthly transactions per customer
    SELECT 
        customer_id,
        DATE_TRUNC('month', transaction_date) AS tx_month,
        COUNT(transaction_id) AS total_tx_count,
        SUM(amount) AS total_tx_amount
    FROM bank_transactions
    WHERE transaction_date >= '2025-01-01'
    GROUP BY customer_id, DATE_TRUNC('month', transaction_date)
),

CustomerCreditProfile AS (
    -- 2. Second CTE: Join transactions with credit balance and rank profiles
    SELECT 
        c.customer_id,
        c.credit_score,
        c.current_balance,
        t.tx_month,
        t.total_tx_amount,
        -- Calculate moving average of transactions using Window Functions
        AVG(t.total_tx_amount) OVER(PARTITION BY c.customer_id ORDER BY t.tx_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS moving_avg_3m
    FROM bank_customers c
    LEFT JOIN CustomerRawTransactions t ON c.customer_id = t.customer_id
),

ChurnRiskAssessment AS (
    -- 3. Third CTE: Apply mathematical logic to flag potential churn
    SELECT 
        customer_id,
        credit_score,
        current_balance,
        moving_avg_3m,
        CASE 
            WHEN moving_avg_3m < 500 AND credit_score < 600 THEN 'High Risk'
            WHEN moving_avg_3m IS NULL THEN 'Inactive / Critical'
            ELSE 'Stable'
        END AS risk_status
    FROM CustomerCreditProfile
)

-- Final Query: Select high-risk credit customers for the risk department
SELECT 
    customer_id,
    credit_score,
    current_balance,
    ROUND(moving_avg_3m, 2) AS average_monthly_volume,
    risk_status
FROM ChurnRiskAssessment
WHERE risk_status IN ('High Risk', 'Inactive / Critical')
ORDER BY current_balance DESC;
