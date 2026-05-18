--Total Customers (Page1)
SELECT COUNT(*) AS VALUE, 'Total Customers' AS LABEL FROM customers

--Total Accounts (Page1)
SELECT COUNT(*) AS VALUE, 'Total Accounts' AS LABEL FROM accounts

--Total Transactions (Page1)
SELECT COUNT(*) AS VALUE, 'Total Transactions' AS LABEL FROM transactions

--Total System Balance (Page1)
SELECT TO_CHAR(SUM(balance), 'FM999,999,999,999.99') AS VALUE, 'Total System Balance' AS LABEL FROM accounts

--Deposits Processed Today (Page1)
SELECT COUNT(*) AS VALUE, 'Deposits Processed Today' AS LABEL FROM deposits WHERE TRUNC(deposit_date) = TRUNC(SYSDATE)

--Transactions Today	(Page1)	
SELECT COUNT(*) AS VALUE, 'Transactions Today' AS LABEL FROM transactions WHERE TRUNC(transaction_date) = TRUNC(SYSDATE)

--Total Active Accounts	(Page1)	
SELECT COUNT(*) AS VALUE, 'Total Active Accounts' AS LABEL FROM accounts WHERE status = 'ACTIVE'

--Pending Loans	(Page1)	
SELECT COUNT(*) AS VALUE, 'Pending Loans' AS LABEL FROM loans WHERE status = 'Pending'

--Recent Transactions (Page1)	
SELECT t.transaction_id, a.account_number, t.transaction_type, TO_CHAR(t.amount, 'FM999,999,999,999.99') 
AS amount, t.transaction_date, t.description 
FROM transactions t 
JOIN accounts a ON t.account_id = a.account_id 
ORDER BY t.transaction_date DESC FETCH FIRST 10 ROWS ONLY