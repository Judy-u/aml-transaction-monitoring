-- Rule 2: Unusual cash withdrawals
-- Alert when an account makes 5 or more cash withdrawals in one calendar week
-- but has 5 or fewer earlier weeks with any cash withdrawal.
-- The rule does not use the Is_laundering column.
-- October and November 2022 are warm-up months, because the rule needs history.
-- Written for DuckDB. The table "transactions" is the SAML-D file.

WITH weekly AS (
    SELECT
        Sender_account,
        CAST(DATE_TRUNC('week', CAST(Date AS DATE)) AS DATE) AS week_start,
        COUNT(*) AS withdrawals,
        ROUND(SUM(Amount), 2) AS total_amount
    FROM transactions
    WHERE Payment_type = 'Cash Withdrawal'
    GROUP BY Sender_account, week_start
),
history AS (
    SELECT
        *,
        COUNT(*) OVER (
            PARTITION BY Sender_account
            ORDER BY week_start
        ) - 1 AS weeks_before
    FROM weekly
)
SELECT
    Sender_account,
    week_start,
    withdrawals,
    weeks_before,
    total_amount
FROM history
WHERE withdrawals >= 5
  AND weeks_before <= 5
  AND week_start >= DATE '2022-12-01'
ORDER BY week_start, withdrawals DESC;
