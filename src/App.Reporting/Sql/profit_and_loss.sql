-- Parameters:
-- :company_id (INTEGER)
-- :from_date (TEXT, yyyy-mm-dd)
-- :to_date (TEXT, yyyy-mm-dd)

WITH ledger_totals AS (
    SELECT
        l.id AS ledger_id,
        l.name AS ledger_name,
        l.ledger_type,
        COALESCE(SUM(vl.credit - vl.debit), 0) AS net_amount
    FROM ledgers l
    LEFT JOIN voucher_lines vl ON vl.ledger_id = l.id
    LEFT JOIN vouchers v ON v.id = vl.voucher_id
    WHERE l.company_id = :company_id
      AND (v.posting_date IS NULL OR (v.posting_date >= :from_date AND v.posting_date <= :to_date))
    GROUP BY l.id, l.name, l.ledger_type
)
SELECT
    SUM(CASE WHEN ledger_type = 3 THEN net_amount ELSE 0 END) AS total_income,
    SUM(CASE WHEN ledger_type = 4 THEN -net_amount ELSE 0 END) AS total_expense,
    SUM(CASE WHEN ledger_type = 3 THEN net_amount ELSE 0 END) -
    SUM(CASE WHEN ledger_type = 4 THEN -net_amount ELSE 0 END) AS net_profit
FROM ledger_totals;
