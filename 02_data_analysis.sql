---- phase 2 data_quality_assessment ----


select *
from banking_transactions.banking_transactions_raw
;

select 
	count(*) as total_records,
	count(transaction_id) as populated_rows_count,
	count(distinct transaction_id) as distinct_count
from banking_transactions.banking_transactions_raw
;

-- Finding: All 1,000 rows have non-NULL transaction IDs, with 995 distinct IDs.
-- Implication: transaction_id fails the uniqueness check for one row per transaction.
-- Follow-up: Identify repeated IDs and compare their rows before deciding how to handle them.


select 
	transaction_id,
	count (*) as row_count
from banking_transactions.banking_transactions_raw
group by transaction_id
having count (*) > 1
;


with duplicate_cte as (
select 
	transaction_id,
	count (*) as row_count
from banking_transactions.banking_transactions_raw
group by transaction_id
having count (*) > 1
)

select *
from banking_transactions.banking_transactions_raw t1
inner join duplicate_cte t2
on t1.transaction_id = t2.transaction_id
order by t1.transaction_id
;

-- Finding: All five repeated transaction IDs have identical raw rows.
-- Impact: The five extra copies add $4,824.90 to SUM(amount_usd).
-- Phase 3 rule: Keep one copy per exact match and verify that 995 rows remain.


select
	column_name,
	count(*) as total_Records,
	count(distinct column_value) as raw_distinct_count,
	count(distinct lower(trim(column_value))) as normalized_distinct_count,
	count(*) filter (where column_value is null) as null_count,
	count(*) filter (where trim(column_value) in ('')) as blank_count,
	count(*) filter(where column_value <> trim(column_value)) as whitespace_count,
	count(*) filter (where lower(trim(column_value)) in ('unknown')) as placeholder_count
from banking_transactions.banking_transactions_raw t
cross join lateral
	jsonb_each_text(to_jsonb(t))
	j(column_name,column_value)
group by column_name
order by column_name
;

-- Finding: No SQL NULLs across the nine raw columns.
-- Channel has 4 blanks and 3 'unknown' values (7 rows, 0.70%).
-- Category and status have fewer distinct values after LOWER(TRIM()).
-- Follow-up: Inspect the raw label variants and their counts before defining cleaning rules.

select 
    column_name,
    QUOTE_NULLABLE(column_value) AS raw_value,
    LOWER(TRIM(column_value)) AS normalized_value,
    COUNT(*) AS row_count
from banking_transactions.banking_transactions_raw t
cross join lateral
	jsonb_each_text(to_jsonb(t))
	j(column_name,column_value)
WHERE column_name IN ('category', 'status', 'channel')
GROUP BY column_name, column_value
ORDER BY column_name, normalized_value, raw_value
;

select 
	min(transaction_date) as earliest_transaction,
	max(transaction_date) as latest_transaction,
	COUNT(*) FILTER (
    WHERE transaction_date < DATE '2025-01-01'
       OR transaction_date >= DATE '2026-01-01'
) AS outside_reporting_period_count,
	count(*) filter (where amount_usd <= 0) as invalid_transaction_count
from banking_transactions.banking_transactions_raw
;
	
-- Finding: Transaction dates range from 2025-01-01 through 2025-12-31.
-- All 1,000 rows fall within the 2025 reporting period and have positive amounts.
-- Phase 3: These checks support retaining the existing dates and amounts.

select 
	account_id,
	count(distinct account_type) as distinct_account_type_count
from banking_transactions.banking_transactions_raw
group by account_id
having count(distinct account_type) > 1
;

-- Finding: All 80 account IDs map to exactly one account type.
-- Implication: Grouping by account type will not split an account across types.
-- Phase 3: Retain the existing account type assignments.


select 
	transaction_type,
	lower(trim(category)) as normalized_category,
	count(*) as row_count
from banking_transactions.banking_transactions_raw
group by transaction_type,normalized_category
order by transaction_type,normalized_category
;

-- Finding: The raw data contains 11 distinct transaction type–category
-- pairs after trimming category labels and standardizing case.
-- Both transfer directions map to Transfer, and Fee maps to Service Fee.
-- These mappings describe the observed data. Business-rule validation
-- requires a reference list of allowed combinations.

	