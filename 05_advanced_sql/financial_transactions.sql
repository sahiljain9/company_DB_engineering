
-- Enterprise Workforce & Business Analytics
-- Module: Safe Financial Transactions
-- Temporary demonstration accounts


CREATE TEMP TABLE demo_accounts (
    account_id INTEGER PRIMARY KEY,
    account_name VARCHAR(100) NOT NULL,
    balance NUMERIC(12, 2) NOT NULL
        CHECK (balance >= 0)
);


-- Initial balances
INSERT INTO demo_accounts
VALUES
    (1, 'Account A', 10000),
    (2, 'Account B', 5000);


SELECT * FROM demo_accounts
ORDER BY account_id;


-- Example 01: Successful atomic transfer
BEGIN;

DO $$
DECLARE
    transfer_amount NUMERIC(12, 2) := 2000;
BEGIN
    -- Validate transfer amount
    IF transfer_amount <= 0 THEN
        RAISE EXCEPTION 'Invalid transfer amount';
    END IF;

    -- Lock accounts in consistent order
    PERFORM account_id
    FROM demo_accounts
    WHERE account_id IN (1, 2)
    ORDER BY account_id
    FOR UPDATE;

    -- Debit only if sufficient balance exists
    UPDATE demo_accounts
    SET balance = balance - transfer_amount
    WHERE account_id = 1
      AND balance >= transfer_amount;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Insufficient funds or missing account';
    END IF;

    -- Credit destination account
    UPDATE demo_accounts
    SET balance = balance + transfer_amount
    WHERE account_id = 2;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Destination account not found';
    END IF;

    RAISE NOTICE 'Transfer successful';
END;
$$;

COMMIT;


-- Verify balances
SELECT * FROM demo_accounts
ORDER BY account_id;


-- Example 02: Reject insufficient funds
DO $$
BEGIN
    BEGIN
        UPDATE demo_accounts
        SET balance = balance - 20000
        WHERE account_id = 1
          AND balance >= 20000;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Insufficient funds'
                USING ERRCODE = 'P0001';
        END IF;

        UPDATE demo_accounts
        SET balance = balance + 20000
        WHERE account_id = 2;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Destination account missing';
        END IF;

    EXCEPTION
        WHEN raise_exception THEN
            RAISE NOTICE 'Transfer rejected: %', SQLERRM;
    END;
END;
$$;


-- Example 03: Validate financial consistency
DO $$
BEGIN
    IF (
        SELECT SUM(balance)
        FROM demo_accounts
    ) IS DISTINCT FROM 15000 THEN
        RAISE EXCEPTION 'Balance consistency test failed';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM demo_accounts
        WHERE balance < 0
    ) THEN
        RAISE EXCEPTION 'Negative balance detected';
    END IF;

    IF (
        SELECT balance
        FROM demo_accounts
        WHERE account_id = 1
    ) IS DISTINCT FROM 8000 THEN
        RAISE EXCEPTION 'Account A balance test failed';
    END IF;

    IF (
        SELECT balance
        FROM demo_accounts
        WHERE account_id = 2
    ) IS DISTINCT FROM 7000 THEN
        RAISE EXCEPTION 'Account B balance test failed';
    END IF;

    RAISE NOTICE 'All financial consistency checks passed';
END;
$$;


-- Final account balances
SELECT * FROM demo_accounts
ORDER BY account_id;


-- Clean up temporary demonstration table
DROP TABLE demo_accounts;
