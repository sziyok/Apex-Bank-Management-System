create or replace TRIGGER trg_validate_account
BEFORE INSERT ON accounts
FOR EACH ROW
BEGIN
    IF :NEW.account_type NOT IN ('SAVINGS','CHECKING','BUSINESS','FOREIGN_CURRENCY') THEN
        RAISE_APPLICATION_ERROR(-20040, 'Invalid account type.');
    END IF;
    IF :NEW.currency NOT IN ('USD','EUR','KZT') THEN
        RAISE_APPLICATION_ERROR(-20041, 'Invalid currency.');
    END IF;
    IF :NEW.balance < 0 THEN
        RAISE_APPLICATION_ERROR(-20042, 'Opening balance cannot be negative.');
    END IF;
END;
/