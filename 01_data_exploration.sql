---- table & schema creation ----

create schema banking_transactions
;

create table if not exists banking_transactions.banking_transactions_raw (

transaction_id   text,
    transaction_date date,
    account_id       text,
    account_type     text,
    transaction_type text,
    category         text,
    channel          text,
    amount_usd       numeric(12, 2),
    status           text
)
;


---- data exploration ----


select *
from banking_transactions.banking_transactions_raw
;

select 
	count (*)
from banking_transactions.banking_transactions_raw
;


select 
	count (distinct transaction_id)
from banking_transactions.banking_transactions_raw
;

select 
	count(distinct account_id)
from banking_transactions.banking_transactions_raw
;


select count(*)
from (
	select 
		distinct *
	from banking_transactions.banking_transactions_raw)
;

-- The raw table has 1,000 rows, 995 distinct non-null transaction IDs,
-- and 80 distinct account IDs.
-- Check for missing IDs, repeated IDs, and exact duplicate rows
-- before using transaction_id as a primary key.


select 
	transaction_id,
	count (*) as distinct_count
from banking_transactions.banking_transactions_raw
group by transaction_id
having count (*) > 1
;

-- The raw table contains 1,000 rows and 995 distinct full rows.
-- Five extra copies could inflate transaction counts and totals.
-- Account for them during the cleaning phase.



select 
	*
from banking_transactions.banking_transactions_raw
where transaction_id is null
or trim(transaction_id) in ('')
;

-- No NULL or blank transaction IDs were found.
-- The 995 distinct full rows have 995 distinct transaction IDs.
-- Use transaction_id as the primary key in the cleaned table.


with duplicate_cte as (
select
	*,
	row_number() over(partition by transaction_id) as row_num
from banking_transactions.banking_transactions_raw

)

select *
from duplicate_cte
where row_num > 1
;

select *
from banking_transactions.banking_transactions_raw
where transaction_id = 'TXN00008'
;

-- verified 5 duplicate counts

---- data coverage ----

select 
	count(*) as total_records,
	count(*) filter (where transaction_date is null) as missing_dates,
	min(transaction_date) as earliest_record,
	max(transaction_date) as latest_record
from banking_transactions.banking_transactions_raw
;

-- All 1,000 raw records have a transaction date.
-- Observed dates range from 2025-01-01 through 2025-12-31.

select 
	transaction_type,
	count (*) as total_records
from banking_transactions.banking_transactions_raw
group by transaction_type
order by transaction_type
;

-- Six transaction types appear in the raw table.
-- Deposits (306) and purchases (280) account for 58.6% of raw rows.
-- Recalculate the distribution after removing exact duplicates.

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

-- No SQL NULLs were found across the nine raw columns.
-- Category labels drop from 13 to 10 after trimming and lowercasing.
-- Channel has 4 blank values and 3 'Unknown' placeholders.
-- Status labels drop from 4 to 3 after normalization, with no extra spaces.

select 
	count(amount_usd) as amount_count,
	min (amount_usd) as minimum_amount,
	max(amount_usd) as maximum_amount,
	round(AVG(amount_usd),2) as avg_amount
from banking_transactions.banking_transactions_raw
;

-- All 1,000 raw records have a transaction amount.
-- Amounts range from $2.33 to $3,497.78 and average $942.51.
-- This baseline includes five exact duplicate copies and all statuses.
	