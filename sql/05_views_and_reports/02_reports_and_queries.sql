--Customer Directory (Page2)
SELECT customer_id, first_name, last_name, date_of_birth, national_id, phone, email, created_at FROM customers ORDER BY customer_id

--Account Overview (Page3)
SELECT a.account_id, a.account_number, c.first_name || ' ' || c.last_name AS customer_name, a.account_type, a.currency, TO_CHAR(a.balance, 'FM999,999,999,999.99') AS balance, a.status, a.date_opened FROM accounts a JOIN customers c ON a.customer_id = c.customer_id ORDER BY a.account_id

--Account Summary	(Page3)
SELECT COUNT(*) AS total_accounts, TO_CHAR(SUM(balance), 'FM999,999,999,999.99') AS total_balance, COUNT(CASE WHEN status = 'ACTIVE' THEN 1 END) AS active_accounts, COUNT(CASE WHEN status = 'FROZEN' THEN 1 END) AS frozen_accounts, COUNT(CASE WHEN status = 'CLOSED' THEN 1 END) AS closed_accounts FROM accounts

--Transaction History (Page4)
SELECT t.transaction_id, t.account_id, c.first_name || ' ' || c.last_name AS customer_name, t.transaction_type, TO_CHAR(t.amount, 'FM999,999,999,999.99') AS amount, t.transaction_date, t.description FROM transactions t JOIN accounts a ON t.account_id = a.account_id JOIN customers c ON a.customer_id = c.customer_id WHERE t.transaction_type LIKE :P4_TRANSACTION_TYPE ORDER BY t.transaction_date DESC

--Recent Transfers (Page5)
SELECT t.transfer_id, src.account_number AS source_account, dst.account_number AS destination_account, TO_CHAR(t.amount, 'FM999,999,999,999.99') AS amount, t.transfer_date FROM transfers t JOIN accounts src ON t.source_account_id = src.account_id JOIN accounts dst ON t.destination_account_id = dst.account_id ORDER BY t.transfer_date DESC

--Recent Deposits	(Page6)
SELECT d.deposit_id, a.account_number, c.first_name || ' ' || c.last_name AS customer_name, TO_CHAR(d.amount, 'FM999,999,999,999.99') AS amount, d.deposit_method, d.deposit_date, e.first_name || ' ' || e.last_name AS processed_by FROM deposits d JOIN accounts a ON d.account_id = a.account_id JOIN customers c ON a.customer_id = c.customer_id JOIN employees e ON d.processed_by = e.employee_id ORDER BY d.deposit_date DESC

--Recent Withdrawals (Page7)
SELECT t.transaction_id, a.account_number, c.first_name || ' ' || c.last_name AS customer_name, TO_CHAR(t.amount, 'FM999,999,999,999.99') AS amount, t.transaction_date, t.description FROM transactions t JOIN accounts a ON t.account_id = a.account_id JOIN customers c ON a.customer_id = c.customer_id WHERE t.transaction_type = 'WITHDRAWAL' ORDER BY t.transaction_date DESC

--Linked Account Balance (Page8)
SELECT a.account_number, a.account_type, a.currency, TO_CHAR(a.balance, 'FM999,999,999,999.99') AS balance FROM cards c JOIN accounts a ON c.account_id = a.account_id WHERE c.card_id = :P8_CARD_ID

--Recent Card Payments (Page8)
SELECT t.transaction_id, c.card_number, c.card_type, a.account_number, cust.first_name || ' ' || cust.last_name AS customer_name, TO_CHAR(t.amount, 'FM999,999,999,999.99') AS amount, t.transaction_date, t.description FROM transactions t JOIN accounts a ON t.account_id = a.account_id JOIN customers cust ON a.customer_id = cust.customer_id JOIN cards c ON c.account_id = a.account_id WHERE t.transaction_type = 'CARD_PAYMENT' ORDER BY t.transaction_date DESC

--Loans Overview (Page9)
SELECT l.loan_id, a.account_number, c.first_name || ' ' || c.last_name AS customer_name, l.loan_type, TO_CHAR(l.principal_amount, 'FM999,999,999,999.99') AS principal_amount, l.interest_rate || '%' AS interest_rate, l.start_date, l.end_date, l.status FROM loans l JOIN accounts a ON l.account_id = a.account_id JOIN customers c ON a.customer_id = c.customer_id ORDER BY l.loan_id

--Active Loans (Page9)
SELECT COUNT(*) AS VALUE, 'Active Loans' AS LABEL FROM loans WHERE status = 'Active'

--Overdue Loans (Page9)
SELECT COUNT(*) AS VALUE, 'Overdue Loans' AS LABEL FROM loans WHERE status = 'Overdue'

--Pending Loans (Page9)
SELECT COUNT(*) AS VALUE, 'Pending Loans' AS LABEL FROM loans WHERE status = 'Pending'

--Total Loan Value (Page9)
SELECT TO_CHAR(SUM(principal_amount), 'FM999,999,999,999.99') AS VALUE, 'Total Loan Value' AS LABEL 
FROM loans WHERE status IN ('Active', 'Approved', 'Partially Paid')

--Employee Directory (Page10)
SELECT e.employee_id, e.first_name || ' ' || e.last_name 
AS full_name, e.position, TO_CHAR(e.salary, 'FM999,999,999,999.99') 
AS salary, b.branch_name, b.city, e.hire_date FROM employees e JOIN branches b ON e.branch_id = b.branch_id 
ORDER BY e.employee_id

--Total Employees (Page10)	
SELECT COUNT(*) AS VALUE, 'Total Employees' AS LABEL FROM employees

--Total Branches (Page10)	
SELECT COUNT(*) AS VALUE, 'Total Branches' AS LABEL FROM branches

--Average Salary (Page10)	
SELECT TO_CHAR(ROUND(AVG(salary), 2), 'FM999,999,999,999.99') AS VALUE, 'Average Salary' 
AS LABEL FROM employees

--Highest Salary(Page10)	
SELECT TO_CHAR(MAX(salary), 'FM999,999,999,999.99') AS VALUE, 'Highest Salary' 
AS LABEL FROM employees

--Top 10 Customers by Balance (Page11)
SELECT c.customer_id, c.first_name || ' ' || c.last_name 
AS customer_name, COUNT(a.account_id) AS total_accounts, TO_CHAR(SUM(a.balance), 'FM999,999,999,999.99') 
AS total_balance FROM customers c JOIN accounts a ON c.customer_id = a.customer_id 
GROUP BY c.customer_id, c.first_name, c.last_name 
ORDER BY SUM(a.balance) DESC FETCH FIRST 10 ROWS ONLY

--Top 10 Most Active Accounts (Page11)
SELECT a.account_number, c.first_name || ' ' || c.last_name 
AS customer_name, a.account_type, COUNT(t.transaction_id) 
AS total_transactions, TO_CHAR(SUM(t.amount), 'FM999,999,999,999.99') AS total_amount 
FROM accounts a JOIN customers c ON a.customer_id = c.customer_id 
JOIN transactions t ON a.account_id = t.account_id 
GROUP BY a.account_number, c.first_name, c.last_name, a.account_type 
ORDER BY COUNT(t.transaction_id) DESC FETCH FIRST 10 ROWS ONLY

--Branch Performance (Page11)
SELECT b.branch_name, b.city, COUNT(DISTINCT e.employee_id) 
AS total_employees, COUNT(DISTINCT d.deposit_id) 
AS total_deposits, TO_CHAR(SUM(d.amount), 'FM999,999,999,999.99') AS total_deposit_amount 
FROM branches b LEFT JOIN employees e ON b.branch_id = e.branch_id LEFT JOIN deposits d ON e.employee_id = d.processed_by 
GROUP BY b.branch_name, b.city ORDER BY SUM(d.amount) DESC NULLS LAST

--Loan Portfolio Summary (Page11)
SELECT loan_type, COUNT(*) AS total_loans, TO_CHAR(SUM(principal_amount), 'FM999,999,999,999.99') 
AS total_principal, TO_CHAR(AVG(interest_rate), 'FM990.99') || '%' 
AS avg_interest_rate, COUNT(CASE WHEN status = 'Active' THEN 1 END) 
AS active, COUNT(CASE WHEN status = 'Overdue' THEN 1 END) AS overdue 
FROM loans GROUP BY loan_type ORDER BY SUM(principal_amount) DESC

--Staff Profile (Page12)
SELECT e.first_name || ' ' || e.last_name AS full_name, e.position, e.salary, e.hire_date, b.branch_name, b.city 
FROM employees e JOIN branches b ON e.branch_id = b.branch_id 
WHERE UPPER(e.first_name || '.' || e.last_name) = UPPER(:APP_USER)

--Position (Page12)
SELECT e.position AS VALUE, 'My Position' AS LABEL FROM employees e 
WHERE UPPER(e.first_name || '.' || e.last_name) = UPPER(:APP_USER)

--My Branch (Page12)
SELECT b.branch_name AS VALUE, 'My Branch' AS LABEL 
FROM employees e JOIN branches b ON e.branch_id = b.branch_id 
WHERE UPPER(e.first_name || '.' || e.last_name) = UPPER(:APP_USER)

--Deposits Processed (Page12)
SELECT COUNT(*) AS VALUE, 'Deposits Processed' AS LABEL 
FROM deposits d JOIN employees e ON d.processed_by = e.employee_id 
WHERE UPPER(e.first_name || '.' || e.last_name) = UPPER(:APP_USER)

--Total Processed (Page12)	
SELECT TO_CHAR(SUM(d.amount), 'FM999,999,999,999.99') AS VALUE, 'Total Amount Processed' AS LABEL 
FROM deposits d JOIN employees e ON d.processed_by = e.employee_id 
WHERE UPPER(e.first_name || '.' || e.last_name) = UPPER(:APP_USER)

--Recently Processed Deposits (Page12)
SELECT d.deposit_id, a.account_number, c.first_name || ' ' || c.last_name AS customer_name, 
(d.amount, 'FM999,999,999,999.99') AS amount, d.deposit_method, d.deposit_date 
FROM deposits d JOIN accounts a ON d.account_id = a.account_id 
JOIN customers c ON a.customer_id = c.customer_id 
JOIN employees e ON d.processed_by = e.employee_id 
WHERE UPPER(e.first_name || '.' || e.last_name) = UPPER(:APP_USER) 
ORDER BY d.deposit_date DESC FETCH FIRST 20 ROWS ONLY