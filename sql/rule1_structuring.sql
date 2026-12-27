-- Rule 1: Structuring
-- Alert when, in one calendar week, an account receives payments of 2,000 to 12,500
-- from 4 or more different senders, where:
--   * most senders pay only once (1.5 payments per sender or fewer), and
--   * 3 or more senders have never paid this account before.
-- The rule does not use the Is_laundering column.
-- October 2022 is a warm-up month: with no history, every sender looks new.
-- Written for DuckDB. The table "transactions" is the SAML-D file.

WITH payments AS (
    SELECT
        Receiver_account,
        Sender_account,
        Amount,
        CAST(Date AS DATE) AS payment_date,
        CAST(DATE_TRUNC('week', CAST(Date AS DATE)) AS DATE) AS week_start
    FROM transactions
),
weekly AS (
    SELECT
        Receiver_account,
        week_start,
        COUNT(*) AS payments,
        COUNT(DISTINCT Sender_account) AS senders,
        ROUND(SUM(Amount), 2) AS total_amount
    FROM payments
    WHERE Amount BETWEEN 2000 AND 12500
    GROUP BY Receiver_account, week_start
),
first_seen AS (
    SELECT
        Receiver_account,
        Sender_account,
        CAST(DATE_TRUNC('week', MIN(payment_date)) AS DATE) AS week_start
    FROM payments
    GROUP BY Receiver_account, Sender_account
),
new_per_week AS (
    SELECT
        Receiver_account,
        week_start,
        COUNT(*) AS new_senders
    FROM first_seen
    GROUP BY Receiver_account, week_start
)
SELECT
    w.Receiver_account,
    w.week_start,
    w.payments,
    w.senders,
    n.new_senders,
    w.total_amount
FROM weekly AS w
JOIN new_per_week AS n
  ON w.Receiver_account = n.Receiver_account
 AND w.week_start = n.week_start
WHERE w.senders >= 4
  AND w.payments <= 1.5 * w.senders
  AND n.new_senders >= 3
ORDER BY w.week_start, w.senders DESC;
