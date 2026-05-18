create or replace PACKAGE BANK_OPS_PKG AS

    
    insufficient_funds EXCEPTION;
    PRAGMA EXCEPTION_INIT(insufficient_funds, -20001);

   
    TYPE acc_record_type IS RECORD (
        acc_id   NUMBER,
        acc_num  VARCHAR2(50),
        bal      NUMBER,
        status   VARCHAR2(20)
    );
    TYPE acc_list_collection IS TABLE OF acc_record_type INDEX BY PLS_INTEGER;


    FUNCTION get_account_risk(p_acc_id IN NUMBER) RETURN VARCHAR2;
    FUNCTION calc_loan_interest(p_loan_id IN NUMBER) RETURN NUMBER;
    FUNCTION calc_transfer_fee(p_amount IN NUMBER) RETURN NUMBER;
    FUNCTION get_customer_total_balance(p_customer_id IN NUMBER) RETURN NUMBER;

    PROCEDURE secure_withdraw(p_account_id IN NUMBER, p_amount IN NUMBER);
    PROCEDURE process_deposit(p_account_id IN NUMBER, p_amount IN NUMBER, p_employee_id IN NUMBER, p_method IN VARCHAR2);
    PROCEDURE process_transfer(p_src_acc IN NUMBER, p_dest_acc IN NUMBER, p_amount IN NUMBER);
    PROCEDURE generate_customer_summary(p_customer_id IN NUMBER);
    PROCEDURE transfer_funds(p_src IN NUMBER, p_dest IN NUMBER, p_amount IN NUMBER);
    PROCEDURE distribute_employees;
    PROCEDURE process_bulk_loan_interest;
    PROCEDURE apply_monthly_fees;
    PROCEDURE process_loan_interest_v2;
    
    
    PROCEDURE run_batch_audit;

END BANK_OPS_PKG;
