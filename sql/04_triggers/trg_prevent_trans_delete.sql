create or replace TRIGGER trg_prevent_trans_delete
BEFORE DELETE ON transactions
BEGIN
    RAISE_APPLICATION_ERROR(-20050, 'Security Violation: Transaction history cannot be deleted.');
END;
/