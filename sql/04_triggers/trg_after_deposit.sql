create or replace TRIGGER trg_after_deposit
AFTER INSERT ON deposits
FOR EACH ROW
BEGIN
    UPDATE accounts
    SET balance = balance + :NEW.amount
    WHERE account_id = :NEW.account_id;

    INSERT INTO transactions (
        account_id,
        transaction_type,
        amount,
        transaction_date,
        description
    )
    VALUES (
        :NEW.account_id,
        'DEPOSIT',
        :NEW.amount,
        :NEW.deposit_date,
        'Deposit via ' || :NEW.deposit_method
    );
END;
/