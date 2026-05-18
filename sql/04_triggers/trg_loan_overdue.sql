create or replace TRIGGER trg_loan_overdue
BEFORE INSERT OR UPDATE ON loans
FOR EACH ROW
BEGIN
    IF :NEW.end_date < SYSDATE AND :NEW.status != 'CLOSED' THEN
        :NEW.status := 'OVERDUE';
    END IF;
END;
/