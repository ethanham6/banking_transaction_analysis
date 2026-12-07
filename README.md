# Banking Transaction Analytics

A PostgreSQL and Power BI portfolio project analyzing 2025 banking transactions. The report shows how posted inflows and outflows changed over time, which categories drove outflows, and how transaction decline rates varied by channel.

## Results at a glance

| Metric | Result |
| --- | ---: |
| Unique transactions | 995 |
| Posted transactions | 940 (94.47%) |
| Pending transactions | 40 (4.02%) |
| Declined transactions | 15 (1.51%) |
| Posted inflows | $646,297.69 |
| Posted outflows | $242,702.98 |
| Net posted cash flow | $403,594.71 |

## Key findings

- **Transfers drove most posted outflows.** Transfer outs totaled **$141,414.11**, or **58.27%** of posted outflows. Cash withdrawals were the next largest category at **$32,356.31**.
- **Net posted cash flow fell in each of the first three months.** It went from **$49,074.72** in January to **$43,559.73** in February and **$34,637.24** in March.
- **ATM had a higher decline rate than ACH despite the same decline count.** Both channels recorded five declines. ATM processed 154 transactions for a **3.25%** decline rate, while ACH processed 202 for a **2.48%** rate. Comparing the counts and rates together shows how transaction volume affects the comparison.

## Dataset

The source file, `01_banking_transactions.csv`, contains **1,000 records** dated January 1 through December 31, 2025. Each record includes a transaction ID and date, account ID and type, transaction type, category, channel, status, and amount in USD. After deduplication, each row represents one transaction.

## PostgreSQL workflow

1. **Profile the raw data.** Loaded the CSV into `banking_transactions.banking_transactions_raw` and checked transaction IDs for duplicates, dates for coverage, amounts for nonpositive values, and account IDs for consistent account types.
2. **Clean and standardize.** Removed five duplicate rows, trimmed and standardized text fields, and mapped missing or blank channels to `Unknown`. All 995 cleaned rows had unique transaction IDs, and seven were labeled `Unknown`.
3. **Define cash flow.** Classified deposits and incoming transfers as inflows, and withdrawals, purchases, fees, and outgoing transfers as outflows. The `banking_transactions.transaction_level` view assigns positive amounts to posted inflows and negative amounts to posted outflows. Pending and declined transactions remain available for status analysis and are excluded from cash flow.
4. **Aggregate and reconcile.** Used SQL to calculate monthly cash flow, status rates, outflows by category, and declines by channel. Cross-checked the headline Power BI results against PostgreSQL.

## Power BI report

The Power BI model uses a transaction-level fact table with date, account, channel, and transaction type dimensions. DAX measures cover transaction volume, posting and decline rates, posted inflows and outflows, net posted cash flow, and month-over-month and year-to-date performance. A PDF export provides a static view of the report.

## Metric definitions

| Metric | Definition |
| --- | --- |
| Posting rate | Posted transactions divided by all cleaned transactions in the current filter context |
| Decline rate | Declined transactions divided by all cleaned transactions in the current filter context |
| Posted outflows | Sum of posted outflow amounts, displayed as a positive total |
| Net posted cash flow | Posted inflows minus posted outflows |
| Posted outflow share | Category posted outflows divided by total posted outflows |

## Reproduce the analysis

1. Import the source CSV into PostgreSQL as `banking_transactions.banking_transactions_raw`.
2. Run the exploration and data-quality queries, then create the `banking_transactions.transaction_level` view before running the KPI queries.
3. Load the view into Power BI Desktop, connect the dimensions to the transaction table, and build the DAX measures.
4. With the full year selected and no additional filters, compare the report to the results above. Check that the three status counts sum to **995** and that posted inflows minus posted outflows equals **$403,594.71**.

## Scope

The analysis describes the transactions recorded in the dataset. A channel’s decline rate shows how often transactions were declined, and the data does not identify the reason for each decline.

**Author** · Ethan Ham
