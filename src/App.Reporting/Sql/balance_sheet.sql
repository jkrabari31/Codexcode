-- Parameters:
-- :company_id (INTEGER)
-- :as_of_date (TEXT, yyyy-mm-dd)

WITH balances AS (
    SELECT
        l.ledger_type,
        COALESCE(SUM(vl.debit - vl.credit), 0) AS debit_minus_credit
    FROM ledgers l
    LEFT JOIN voucher_lines vl ON vl.ledger_id = l.id
    LEFT JOIN vouchers v ON v.id = vl.voucher_id
    WHERE l.company_id = :company_id
      AND (v.posting_date IS NULL OR v.posting_date <= :as_of_date)
    GROUP BY l.ledger_type
)
SELECT
    SUM(CASE WHEN ledger_type = 1 THEN debit_minus_credit ELSE 0 END) AS assets,
    SUM(CASE WHEN ledger_type = 2 THEN -debit_minus_credit ELSE 0 END) AS liabilities,
    SUM(CASE WHEN ledger_type = 5 THEN -debit_minus_credit ELSE 0 END) AS equity,
    (
        SUM(CASE WHEN ledger_type = 2 THEN -debit_minus_credit ELSE 0 END) +
        SUM(CASE WHEN ledger_type = 5 THEN -debit_minus_credit ELSE 0 END)
    ) AS liabilities_plus_equity
FROM balances;
