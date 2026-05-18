create or replace TRIGGER trg_account_status_audit
AFTER UPDATE OF status ON accounts
FOR EACH ROW
BEGIN
    DBMS_OUTPUT.PUT_LINE(
        'AUDIT: Account ' || :OLD.account_id ||
        ' changed status from ' || :OLD.status ||
        ' to ' || :NEW.status
    );
END;
/