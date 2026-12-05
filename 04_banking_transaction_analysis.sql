---- banking transaction analysis ----

select 
	*
from banking_transactions.transaction_level
;

select 	
	status,
	count(*) as transaction_count,
	round(count(*) * 100.0 / sum(count(*)) over(),2) as percentage_of_transactions,
	sum(amount_usd) as total_amount
 from banking_transactions.transaction_level
 group by status
 ;

-- Of 995 transactions, 940 were posted (94.47%),
-- 40 were pending (4.02%), and 15 were declined (1.51%).
-- Posted transactions totaled $889,000.67 in gross volume.
-- Pending and declined amounts are included in the status breakdown
-- and excluded from posted cash-flow metrics.

select 

	count (*) as total_records,

	sum(signed_posted_amount_usd) filter (where transaction_direction = 'Inflow') as total_inflow_amount,

	-sum(signed_posted_amount_usd) filter (where transaction_direction = 'Outflow') as total_outflow_amount,

	sum(signed_posted_amount_usd) as net_flow

from banking_transactions.transaction_level

where status = 'Posted'

;

-- Across 940 posted transactions, inflows exceeded outflows by $403,594.71.
-- Gross posted volume was $889,000.67, the sum of inflows and outflows.

select 
	date_trunc('month', transaction_date)::date as date_month,
	count (*) as total_records,
	sum(signed_posted_amount_usd) filter (where transaction_direction = 'Inflow') as total_inflow_amount,
	-sum(signed_posted_amount_usd) filter (where transaction_direction = 'Outflow') as total_outflow_amount,
	sum(signed_posted_amount_usd) as net_flow
from banking_transactions.transaction_level
where status = 'Posted'
group by date_month
order by date_month
;

-- November had the most posted transactions (94).
-- January had the highest net inflow ($49,074.72) with 69 posted transactions.
-- May had the lowest net inflow ($11,551.92).
-- Inflows exceeded outflows in all 12 months.

select 
	channel,
	count(*) as total_transactions,
	count(*) filter (where status = 'Posted') as posted_count,
	count(*) filter (where status = 'Declined') as Declined_count,
	round(count(*) filter (where status = 'Declined') * 100.0 / count(*),2) as declined_rate 
from banking_transactions.transaction_level
group by channel
order by declined_rate desc
;
	
-- Online handled the most transactions (216), with 1 decline (0.46%).
-- ATM had the highest observed decline rate (3.25%, 5 of 154).
-- ACH also had 5 declines across 202 transactions, for a rate of 2.48%.
-- Four transactions displayed a blank channel and three were labeled Unknown.

select 
	category,
	count (*) as total_records,
	round(-sum(signed_posted_amount_usd),2) as total_outflow_amount,
	round(-sum(signed_posted_amount_usd) * 100.0 / sum(-sum(signed_posted_amount_usd)) over(),2) as outflow_share_pct
from banking_transactions.transaction_level
where status = 'Posted'
and transaction_direction = 'Outflow'
group by category
order by total_outflow_amount desc
;

-- Transfers accounted for $141,414.11 across 139 posted transactions,
-- representing 58.27% of all posted outflow dollars.
-- Cash Withdrawal was the largest non-transfer category at $32,356.31.
-- Excluding transfers, posted outflows totaled $101,288.87.

select 
	transaction_type,
	count (*) as total_records,
	SUM(signed_posted_amount_usd) AS signed_transfer_amount
from banking_transactions.transaction_level
where status = 'Posted'
and transaction_type in ('Transfer In', 'Transfer Out')
group by transaction_type
order by signed_transfer_amount desc
;

-- 128 posted Transfer In rows totaled $135,535.78.
-- 139 posted Transfer Out rows totaled $141,414.11.
-- Transfer rows reduced overall posted net inflow by $5,878.33.
-- Net inflow excluding transfers was $409,473.04.


select 
	transaction_type,
	count (*) as total_records,
	sum(signed_posted_amount_usd) filter (where transaction_direction = 'Inflow') as total_inflow_amount,
	-sum(signed_posted_amount_usd) filter (where transaction_direction = 'Outflow') as total_outflow_amount,
	sum(signed_posted_amount_usd) as net_flow
from banking_transactions.transaction_level
where status = 'Posted'
group by transaction_type
order by net_flow desc
;

-- Deposits were the largest source of posted inflows
-- ($510,761.91 across 285 transactions).
-- Transfer Out was the largest outflow type ($141,414.11).
-- Purchases were the largest non-transfer outflow type
-- ($68,404.61 across 262 transactions).	



select 
	account_type,
	count (*) as total_records,
	sum(signed_posted_amount_usd) filter (where transaction_direction = 'Inflow') as total_inflow_amount,
	-sum(signed_posted_amount_usd) filter (where transaction_direction = 'Outflow') as total_outflow_amount,
	sum(signed_posted_amount_usd) as net_flow
from banking_transactions.transaction_level
where status = 'Posted'
group by account_type
order by net_flow desc
;

-- Checking accounted for 56.06% of posted transactions (527 of 940).
-- Savings accounted for 68.41% of posted net inflow ($276,097.37).
-- Both account types recorded positive net flow, including transfers.

Include total, posted, pending, and declined counts, posting and decline rates, and posted inflow, outflow, and net flow.

select 
	count (*) as total_records,
	sum(amount_usd) as total_recorded_amount_usd,
	count(*) filter (where status = 'Posted') as posted_status_count,
	count(*) filter (where status = 'Pending') as pending_status_count,
	count(*) filter (where status = 'Declined') as declined_status_count,
	round(count(*) filter (where status = 'Posted') * 100.0 / count(*),2) as posting_rate,
	round(count(*) filter (where status = 'Declined') * 100.0 / count(*),2) as Declined_rate,
	sum(amount_usd) filter (where status = 'Posted' and transaction_direction = 'Inflow') as posted_inflow_total,
	sum(amount_usd) filter (where status = 'Posted' and transaction_direction = 'Outflow') as posted_Outflow_total,
	sum(signed_posted_amount_usd) filter (where status = 'Posted') as net_flow
from banking_transactions.transaction_level
;

-- The status counts reconcile to 995 transactions.
-- Posting and decline rates use all transactions as the denominator.
-- Posted inflows minus posted outflows equal $403,594.71 in net inflow.
-- Use this row to validate the Power BI measures with all filters cleared.
	
	
	
	