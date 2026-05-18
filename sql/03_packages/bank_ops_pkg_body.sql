create or replace PACKAGE BODY BANK_OPS_PKG AS

--------------------------------------------------
-- 1. Account Risk
--------------------------------------------------
FUNCTION get_account_risk(p_acc_id IN NUMBER)
RETURN VARCHAR2 IS
    v_balance NUMBER;
BEGIN
    SELECT balance
    INTO v_balance
    FROM accounts
    WHERE account_id = p_acc_id;

    IF v_balance < 0 THEN
        RETURN 'HIGH RISK';
    ELSIF v_balance < 100000 THEN
        RETURN 'STABLE';
    ELSE
        RETURN 'LOW RISK / VIP';
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'ACCOUNT NOT FOUND';
END get_account_risk;

--------------------------------------------------
-- 2. Loan Interest
--------------------------------------------------
FUNCTION calc_loan_interest(p_loan_id IN NUMBER)
RETURN NUMBER IS
    v_principal NUMBER;
    v_rate NUMBER;
BEGIN
    SELECT principal_amount, interest_rate
    INTO v_principal, v_rate
    FROM loans
    WHERE loan_id = p_loan_id;

    RETURN v_principal * (v_rate / 100);

EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN 0;
    WHEN OTHERS THEN RETURN NULL;
END calc_loan_interest;

--------------------------------------------------
-- 3. Transfer Fee
--------------------------------------------------
FUNCTION calc_transfer_fee(p_amount IN NUMBER)
RETURN NUMBER IS
BEGIN
    RETURN CASE
        WHEN p_amount < 1000 THEN 0
        WHEN p_amount <= 5000 THEN p_amount * 0.01
        ELSE 50
    END;
END calc_transfer_fee;

--------------------------------------------------
-- 4. Total Balance
--------------------------------------------------
FUNCTION get_customer_total_balance(p_customer_id IN NUMBER)
RETURN NUMBER IS
    v_total NUMBER := 0;
BEGIN
    SELECT NVL(SUM(balance),0)
    INTO v_total
    FROM accounts
    WHERE customer_id = p_customer_id
    AND status = 'ACTIVE';

    RETURN v_total;

EXCEPTION
    WHEN OTHERS THEN RETURN 0;
END get_customer_total_balance;

--------------------------------------------------
-- 5. Secure Withdraw
--------------------------------------------------
PROCEDURE secure_withdraw(
    p_account_id IN NUMBER,
    p_amount IN NUMBER
) IS
    v_balance NUMBER;
    v_status VARCHAR2(20);
BEGIN
    SELECT balance, status
    INTO v_balance, v_status
    FROM accounts
    WHERE account_id = p_account_id
    FOR UPDATE;

    IF v_status <> 'ACTIVE' THEN
        RAISE_APPLICATION_ERROR(-20003,'Account not active');
    END IF;

    IF v_balance < p_amount THEN
        RAISE insufficient_funds;
    END IF;

    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_account_id;

    INSERT INTO transactions (
        account_id,
        transaction_type,
        amount,
        transaction_date,
        description
    )
    VALUES (
        p_account_id,
        'WITHDRAWAL',
        p_amount,
        SYSDATE,
        'Withdrawal'
    );

EXCEPTION
    WHEN insufficient_funds THEN
        RAISE_APPLICATION_ERROR(-20001,'Insufficient funds');
END secure_withdraw;

--------------------------------------------------
-- 6. Deposit
--------------------------------------------------
PROCEDURE process_deposit(
    p_account_id IN NUMBER,
    p_amount IN NUMBER,
    p_employee_id IN NUMBER,
    p_method IN VARCHAR2
) IS
BEGIN
    INSERT INTO deposits (
        account_id,
        amount,
        deposit_method,
        deposit_date,
        processed_by
    )
    VALUES (
        p_account_id,
        p_amount,
        p_method,
        SYSDATE,
        p_employee_id
    );
    -- Balance update handled automatically by trg_after_deposit trigger
END process_deposit;

--------------------------------------------------
-- 7. Transfer
--------------------------------------------------
PROCEDURE process_transfer(
    p_src_acc IN NUMBER,
    p_dest_acc IN NUMBER,
    p_amount IN NUMBER
) IS
BEGIN
    secure_withdraw(p_src_acc, p_amount);

    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_dest_acc;

    INSERT INTO transfers (
        source_account_id,
        destination_account_id,
        amount,
        transfer_date
    )
    VALUES (
        p_src_acc,
        p_dest_acc,
        p_amount,
        SYSDATE
    );

    COMMIT;
END process_transfer;

--------------------------------------------------
-- 8. Monthly Fees (FIXED NAME)
--------------------------------------------------
PROCEDURE apply_monthly_fees IS
    v_fee NUMBER := 10;
BEGIN
    FOR r IN (SELECT account_id FROM accounts WHERE status='ACTIVE') LOOP
        UPDATE accounts
        SET balance = balance - v_fee
        WHERE account_id = r.account_id;
    END LOOP;

    COMMIT;
END apply_monthly_fees;

--------------------------------------------------
-- 9. Customer Summary
--------------------------------------------------
PROCEDURE generate_customer_summary(
    p_customer_id IN NUMBER
) IS
    v_full_name VARCHAR2(255);
    v_total NUMBER := 0;
BEGIN
    SELECT first_name || ' ' || last_name
    INTO v_full_name
    FROM customers
    WHERE customer_id = p_customer_id;

    DBMS_OUTPUT.PUT_LINE('Customer: ' || v_full_name);

    FOR r IN (
        SELECT account_number, account_type, balance
        FROM accounts
        WHERE customer_id = p_customer_id
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(r.account_number || ' | ' || r.account_type || ' | ' || r.balance);
        v_total := v_total + r.balance;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Total: ' || v_total);
END generate_customer_summary;

--------------------------------------------------
-- 10. Transfer Funds
--------------------------------------------------
PROCEDURE transfer_funds(
    p_src IN NUMBER,
    p_dest IN NUMBER,
    p_amount IN NUMBER
) IS
BEGIN
    secure_withdraw(p_src, p_amount);

    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_dest;

    INSERT INTO transfers (
        source_account_id,
        destination_account_id,
        amount,
        transfer_date
    )
    VALUES (
        p_src,
        p_dest,
        p_amount,
        SYSDATE
    );

    COMMIT;
END transfer_funds;

--------------------------------------------------
-- 11. Distribute Employees
--------------------------------------------------
PROCEDURE distribute_employees IS
    TYPE t IS TABLE OF NUMBER;
    v t;
    i NUMBER := 1;
BEGIN
    SELECT branch_id BULK COLLECT INTO v FROM branches;

    FOR e IN (SELECT employee_id FROM employees) LOOP
        UPDATE employees
        SET branch_id = v(i)
        WHERE employee_id = e.employee_id;

        i := i + 1;
        IF i > v.COUNT THEN i := 1; END IF;
    END LOOP;

    COMMIT;
END distribute_employees;

--------------------------------------------------
-- 12. Bulk Loan Interest
--------------------------------------------------
PROCEDURE process_bulk_loan_interest IS
    v_interest NUMBER;
BEGIN
    FOR r IN (
        SELECT loan_id, account_id
        FROM loans
        WHERE status = 'Active'
    ) LOOP
        v_interest := calc_loan_interest(r.loan_id);

        INSERT INTO transactions (
            account_id,
            transaction_type,
            amount,
            transaction_date,
            description
        )
        VALUES (
            r.account_id,
            'WITHDRAWAL',
            v_interest,
            SYSDATE,
            'Loan interest charge'
        );
    END LOOP;

    COMMIT;
END process_bulk_loan_interest;

--------------------------------------------------
-- 21. V2 (FIXED: MUST MATCH SPEC)
--------------------------------------------------
PROCEDURE process_loan_interest_v2 IS
BEGIN
    process_bulk_loan_interest;
END process_loan_interest_v2;



--------------------------------------------------
-- 22 & 23. Collections: Batch Audit & In-Memory Processing
--------------------------------------------------
PROCEDURE run_batch_audit IS
    -- Use the global collection type defined in the Specification
    v_cache      acc_list_collection; 
    v_idx        PLS_INTEGER;
    v_total_cash NUMBER := 0;
    v_count      NUMBER := 0;
BEGIN
    -- 1. Data Loading Phase
    -- We load active account data into the RAM collection.
    -- This minimizes disk I/O for heavy summary calculations.
    FOR rec IN (
        SELECT account_id, account_number, balance, status 
        FROM accounts 
        WHERE status = 'ACTIVE'
    ) LOOP
        v_cache(rec.account_id).acc_id  := rec.account_id;
        v_cache(rec.account_id).acc_num := rec.account_number;
        v_cache(rec.account_id).bal     := rec.balance;
        v_cache(rec.account_id).status  := rec.status;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('--- BANK END-OF-DAY AUDIT (Using PL/SQL Collections) ---');
    DBMS_OUTPUT.PUT_LINE('Timestamp: ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS'));

    -- 2. In-Memory Processing Phase
    -- Iterate through the collection using FIRST and NEXT.
    -- All mathematical operations are performed in RAM for high speed.
    v_idx := v_cache.FIRST;
    
    WHILE v_idx IS NOT NULL LOOP
        -- Aggregation
        v_total_cash := v_total_cash + v_cache(v_idx).bal;
        v_count := v_count + 1;
        
        -- Display individual record details from memory
        DBMS_OUTPUT.PUT_LINE('Acc Num: ' || v_cache(v_idx).acc_num || ' | Balance: ' || v_cache(v_idx).bal);
        
        -- Move to the next index in the associative array
        v_idx := v_cache.NEXT(v_idx);
    END LOOP;

    -- 3. Summary Output
    DBMS_OUTPUT.PUT_LINE('-------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Total Active Accounts Processed: ' || v_count);
    DBMS_OUTPUT.PUT_LINE('Total Bank Liquidity (Aggregated): ' || v_total_cash);
    
    IF v_count > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Average Account Balance: ' || ROUND(v_total_cash / v_count, 2));
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Audit Error: ' || SQLERRM);
END run_batch_audit;
END BANK_OPS_PKG;