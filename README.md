# AML transaction monitoring: SQL rules, machine learning and Power BI

A small transaction monitoring system built on 9.5 million synthetic bank payments. Two SQL rules, based on how a financial crime analyst thinks, are combined with a machine learning model that looks for laundering the rules were not written for. The alerts are shown in a Power BI dashboard.

![Dashboard](images/dashboard.png)

## Main results

| | Alerts | Real alerts | What it caught |
|---|---|---|---|
| Rule 1: Structuring (all months) | 697 | 332 (48%) | 75% of structuring payments |
| Rule 2: Unusual cash withdrawals (from December) | 230 | 87 (38%) | 58 of 85 laundering accounts (68%) |
| Model, top 1,000 alerts (June to August, unseen data) | 1,000 | 852 (85%) | 1,929 of 2,734 laundering payments (71%) |

An alert is one account in one week. It is "real" if the account was part of at least one laundering payment that week.

I did not use accuracy. Only 0.1% of payments are laundering, so a system that never raises an alert would be 99.9% accurate and useless. I looked at how much laundering was caught and how many alerts were false alarms.

## Data

[SAML-D](https://www.kaggle.com/datasets/berkanoztas/synthetic-transaction-monitoring-dataset-aml), a synthetic dataset by Berkan Oztas and co-authors at Bournemouth University, described in *Enhancing Anti-Money Laundering: Development of a Synthetic Transaction Monitoring Dataset*. It has 9,504,852 payments from October 2022 to August 2023, of which 9,873 are laundering, in 17 patterns. No real customers are involved. The data is not stored in this repository. To run the notebook, download it from Kaggle.

## Approach

**Rule 1: Structuring.** Many different people each send one medium payment to the same account in a short time.

| Version | Change | Alerts | Real | Structuring payments caught |
|---|---|---|---|---|
| 1 | 4 or more senders of 2,000 to 12,500 in a week | 29,129 | 1.2% | 76% |
| 2 | Most senders pay only once | 9,130 | 3.6% | 75% |
| 3 | 3 or more senders are new to the account | 697 | 47.6% | 75% |

**Rule 2: Unusual cash withdrawals.** Amounts did not help, because normal and laundering withdrawals both average about 150. The account's history did: the rule looks for 5 or more withdrawals in a week from an account that rarely used cash before.

**Model.** A gradient boosting model (scikit-learn) scores each account each week. It uses payments in and out, number of senders and receivers, new senders and receivers, cash withdrawals, cross-border payments, and the account's usual activity before that week. It was trained on December to May and tested on June to August.

It caught some of all 17 patterns. It was strongest on sudden changes in behaviour (96 to 98%), structuring (92%) and fan-in (91%), and weakest on smurfing (35%) and bipartite (34%).

## Limitations

- **The data is synthetic.** After the first month, Rule 1 had no false alarms at all. I checked whether new senders were giving the answer away. They were not: only about 1% of new sender and receiver pairs involved laundering. But no normal account in this data suddenly gets several new senders, as a new shop or a fundraiser would. I would expect more false alarms in a real bank.
- **The rule limits were chosen on the same data they are measured on**, so the rule results are optimistic. The model was tested on later months it had not seen.
- **The rules need history.** October is a warm-up month for Rule 1, and October and November for Rule 2.

## Next steps

Improve smurfing detection by looking at groups of connected accounts instead of one account at a time.

## Files

- `aml_monitoring.ipynb`: the full analysis
- `sql/rule1_structuring.sql` and `sql/rule2_cash_withdrawals.sql`: the final rules as single queries
- `dashboard/AML_dashboard.pbix`: the Power BI report

**Tools:** Python, pandas, SQL (DuckDB), scikit-learn, Power BI
