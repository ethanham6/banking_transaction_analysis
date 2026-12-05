
---- phase 3 cleaning and transformations ----

select *
from banking_transactions.banking_transactions_raw
;

with duplicate_cte as (

select distinct *
from banking_transactions.banking_transactions_raw



),

normalized_cte as (

select 
	transaction_id,
	transaction_date,
	upper(trim(account_id)) as account_id,
	initcap(trim(account_type)) as account_type,
	initcap(trim(transaction_type)) as transaction_type,
	initcap(trim(category)) as category,
	initcap(trim(channel)) as channel,
	amount_usd,
	initcap(trim(status)) as status
from duplicate_cte

)

select 
	count(*) as total_records,
	count(distinct transaction_id) as unique_transaction_id_count,
	min(transaction_date) as ealiest_date,
	max(transaction_date) as latest_date,
	count(distinct account_id) as unique_account_id_count,
	count(distinct account_type) as unique_account_type_count,
	count(distinct transaction_type) as unique_transaction_type_count,
	count(distinct category) as unique_category_count,
	count(distinct channel) as unique_channel_count,
	min(amount_usd) as min_amount,
	max(amount_usd) as max_amount,
	count(distinct status) as unique_status_count,
	(SELECT COUNT(*) FROM duplicate_cte) AS records_after_dedup,
	COUNT(DISTINCT (transaction_type, category)) AS transaction_type_category_count,
	COUNT(amount_usd) AS populated_amount_count
from normalized_cte
;

-- Phase 3 findings
-- Removed 5 exact duplicate rows (0.50% of the 1,000 source rows).
-- Retained 995 rows with 995 distinct, non-null transaction IDs.
-- Transactions span 2025-01-01 through 2025-12-31 across 80 accounts.
-- The cleaned data has 2 account types, 6 transaction types, 10 categories,
-- 9 channels, and 3 statuses.
-- The 11 transaction type and category combinations match Phase 2.
-- All 995 amounts are populated and range from $2.33 to $3,497.78.


with duplicate_cte as (

select distinct *
from banking_transactions.banking_transactions_raw



),

normalized_cte as (

select 
	transaction_id,
	transaction_date,
	upper(trim(account_id)) as account_id,
	initcap(trim(account_type)) as account_type,
	initcap(trim(transaction_type)) as transaction_type,
	initcap(trim(category)) as category,
	initcap(trim(channel)) as channel,
	amount_usd,
	initcap(trim(status)) as status
from duplicate_cte

),

transaction_direction_cte as (
select 
	*,
	case 	
		when transaction_type in ('Deposit', 'Transfer In')
		then 'Inflow'
		when transaction_type in ('Purchase', 'Withdrawal', 'Fee', 'Transfer Out')
		then 'Outflow'
		else 'Unmapped'
	end as transaction_direction
from normalized_cte
	
)	
	
select 
	count(*) as total_records,
	count(*) filter (where transaction_direction in ('Outflow')) as outflow_count,
	count(*) filter (where transaction_direction in ('Inflow')) as inflow_count,
	count(*) filter (where transaction_direction in ('Unmapped')) as unmapped_count
from transaction_direction_cte
;

-- Validated transaction direction across all statuses.
-- All 995 transactions were mapped: 555 outflows and 440 inflows.
-- No unmapped transaction types were found.



with duplicate_cte as (

select distinct *
from banking_transactions.banking_transactions_raw



),

normalized_cte as (

select 
	transaction_id,
	transaction_date,
	upper(trim(account_id)) as account_id,
	initcap(trim(account_type)) as account_type,
	initcap(trim(transaction_type)) as transaction_type,
	initcap(trim(category)) as category,
	initcap(trim(channel)) as channel,
	amount_usd,
	initcap(trim(status)) as status
from duplicate_cte

),

transaction_direction_cte as (
select 
	*,
	case 	
		when transaction_type in ('Deposit', 'Transfer In')
		then 'Inflow'
		when transaction_type in ('Purchase', 'Withdrawal', 'Fee', 'Transfer Out')
		then 'Outflow'
		else 'Unmapped'
	end as transaction_direction
from normalized_cte
	
)	

select 
	transaction_direction,
	status,
	count(*),
	round(sum(amount_usd),2) as total_amount_usd
from transaction_direction_cte
group by transaction_direction, status
order by transaction_direction
;

-- 940 posted transactions qualify for the cash-flow metric.
-- 40 pending and 15 declined transactions remain available for status reporting.
-- Posted inflows of $646,297.69 less posted outflows of $242,702.98
-- produce net posted cash flow of $403,594.71.


with duplicate_cte as (

select distinct *
from banking_transactions.banking_transactions_raw



),

normalized_cte as (

select 
	transaction_id,
	transaction_date,
	upper(trim(account_id)) as account_id,
	initcap(trim(account_type)) as account_type,
	initcap(trim(transaction_type)) as transaction_type,
	initcap(trim(category)) as category,
	initcap(trim(channel)) as channel,
	amount_usd,
	initcap(trim(status)) as status
from duplicate_cte

),

transaction_direction_cte as (
select 
	*,
	case 	
		when transaction_type in ('Deposit', 'Transfer In')
		then 'Inflow'
		when transaction_type in ('Purchase', 'Withdrawal', 'Fee', 'Transfer Out')
		then 'Outflow'
		else 'Unmapped'
	end as transaction_direction
from normalized_cte
	
)	

select 
	count(*) as total_records,
	count(*) filter (where transaction_direction = 'Inflow') as inflow_count,
	count(*) filter (where transaction_direction = 'Outflow') as outflow_count,
	sum(amount_usd) filter (where transaction_direction = 'Inflow') as inflow_total,
	sum(amount_usd) filter (where transaction_direction = 'Outflow') as outflow_total,
	coalesce((sum(amount_usd) filter (where transaction_direction = 'Inflow')),0) 
	- 
	coalesce((sum(amount_usd) filter (where transaction_direction = 'Outflow')),0) as net_posted_cash_flow
from transaction_direction_cte
where status = 'Posted'
;

-- Posted inflows:  $646,297.69 across 413 transactions.
-- Posted outflows: $242,702.98 across 527 transactions.
-- Net posted cash flow: $403,594.71.


with duplicate_cte as (

select distinct *
from banking_transactions.banking_transactions_raw



),

normalized_cte as (

select 
	transaction_id,
	transaction_date,
	upper(trim(account_id)) as account_id,
	initcap(trim(account_type)) as account_type,
	initcap(trim(transaction_type)) as transaction_type,
	initcap(trim(category)) as category,
	initcap(trim(channel)) as channel,
	amount_usd,
	initcap(trim(status)) as status
from duplicate_cte

),

transaction_direction_cte as (
select 
	*,
	case 	
		when transaction_type in ('Deposit', 'Transfer In')
		then 'Inflow'
		when transaction_type in ('Purchase', 'Withdrawal', 'Fee', 'Transfer Out')
		then 'Outflow'
		else 'Unmapped'
	end as transaction_direction
from normalized_cte
	
)	

select 
	date_trunc('month',transaction_date)::Date as date_month,
	count(*) as total_records,
	count(*) filter (where transaction_direction = 'Inflow') as inflow_count,
	count(*) filter (where transaction_direction = 'Outflow') as outflow_count,
	sum(amount_usd) filter (where transaction_direction = 'Inflow') as inflow_total,
	sum(amount_usd) filter (where transaction_direction = 'Outflow') as outflow_total,
	coalesce((sum(amount_usd) filter (where transaction_direction = 'Inflow')),0) 
	- 
	coalesce((sum(amount_usd) filter (where transaction_direction = 'Outflow')),0) as net_posted_cash_flow
from transaction_direction_cte
where status = 'Posted'
group by date_month
order by date_month asc
;

-- Monthly posted cash flow reconciles to the 2025 annual totals.
-- January had the highest net posted cash flow ($49,074.72).
-- May had the lowest ($11,551.92) and the lowest posted inflow ($33,348.54).
-- All 12 months had positive net posted cash flow.

create or replace view banking_transactions.transaction_level as (


with duplicate_cte as (

select distinct *
from banking_transactions.banking_transactions_raw



),

normalized_cte as (

select 
	transaction_id,
	transaction_date,
	upper(trim(account_id)) as account_id,
	initcap(trim(account_type)) as account_type,
	initcap(trim(transaction_type)) as transaction_type,
	initcap(trim(category)) as category,
	case
		when initcap(trim(channel)) is null
		or initcap(trim(channel)) in ('')
		then 'Unknown'
		when initcap(trim(channel)) in ('Atm')
		then 'ATM'
		when initcap(trim(channel)) in ('Ach')
		then 'ACH'
		else initcap(trim(channel))
	end as channel,
	amount_usd,
	initcap(trim(status)) as status
from duplicate_cte

),

transaction_direction_cte as (
select 
	*,
	case 	
		when transaction_type in ('Deposit', 'Transfer In')
		then 'Inflow'
		when transaction_type in ('Purchase', 'Withdrawal', 'Fee', 'Transfer Out')
		then 'Outflow'
		else 'Unmapped'
	end as transaction_direction
from normalized_cte
	
),

transaction_level_cte as (
select 
	*,
	case 
		when status = 'Posted' 
		and transaction_direction = 'Inflow'
		then amount_usd
		when transaction_direction = 'Outflow'
		and status = 'Posted' 
		then -amount_usd
		else null
	end as signed_posted_amount_usd
	
from transaction_direction_cte

)

select *
from transaction_level_cte

)
;

SELECT
    COUNT(*) AS total_rows,
    COUNT(signed_posted_amount_usd) AS signed_amount_rows,
    SUM(signed_posted_amount_usd) AS net_posted_cash_flow
FROM banking_transactions.transaction_level
;

-- Phase 3 complete. Removed 5 exact duplicate rows from 1,000 source rows.
-- The transaction-level view retains 995 rows across all statuses.
-- Signed amounts are populated for 940 posted transactions.
-- Net posted cash flow reconciles to $403,594.71.

select 
	count(*) as total_rows,
	count(*) filter (where channel in ('Atm', 'Ach')) as value_check,
	COUNT(*) FILTER (
    WHERE channel IS NULL
    OR TRIM(channel) = ''
) AS missing_values,
	count(*) filter (where channel in ('Unknown')) as unknown_values_count 
from  banking_transactions.transaction_level
;


select *
from banking_transactions.transaction_level
;


select 
	count(*) as total_rows,
	count(distinct transaction_id) as unique_ids,
	count(distinct channel) as unique_channels,
	count(*) filter (where status in ('Posted')) as posted_count,
	sum(signed_posted_amount_usd) filter (where status in ('Posted')) as net_flow 
from  banking_transactions.transaction_level