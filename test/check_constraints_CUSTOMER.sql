SET NOCOUNT ON;
SET XACT_ABORT OFF;
BEGIN TRANSACTION;

DECLARE @id          INT         = (SELECT ISNULL(MAX(CUST_ID), 0) + 1 FROM CUSTOMER);  -- unused ID
DECLARE @existing_id INT         = (SELECT MIN(CUST_ID) FROM CUSTOMER);                -- loaded ID
DECLARE @state       VARCHAR(50) = (SELECT MIN(CUST_STATE_PROVINCE) FROM STATE_PROVINCE);

/* ---------------- Positive tests ---------------- */

-- P1: fully valid customer
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id, 'Test', 'Customer', 'F', 1985, 'Married', 'C', 5000, '555-0100', 'test@example.com',
        '1 Test St', '00000', 'Testville', @state);
    PRINT 'PASS  P1: valid customer accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P1: valid customer rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- P2: unknown marital status and income level stored as NULL (allowed)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 1, 'Test', 'Unknowns', 'M', 1990, NULL, NULL, 1500, '555-0101', 'test1@example.com',
        '2 Test St', 'AB1 2CD', 'Testville', @state);
    PRINT 'PASS  P2: NULL marital status and income level accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P2: NULL marital/income rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- P3: lower boundaries (year 1900, income 'A', smallest positive credit limit)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 2, 'Test', 'LowEdge', 'F', 1900, 'Widowed', 'A', 1, '555-0102', 'test2@example.com',
        '3 Test St', '00000', 'Testville', @state);
    PRINT 'PASS  P3: lower boundary values accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P3: lower boundary values rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- P4: upper boundaries (year 2026, income 'L')
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 3, 'Test', 'HighEdge', 'M', 2026, 'Single', 'L', 15000, '555-0103', 'test3@example.com',
        '4 Test St', '00000', 'Testville', @state);
    PRINT 'PASS  P4: upper boundary values accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P4: upper boundary values rejected -> ' + ERROR_MESSAGE();
END CATCH;

/* ---------------- Negative tests ---------------- */

-- N1: gender not M/F (CK_CUSTOMER_GENDER)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 10, 'Bad', 'Gender', 'X', 1985, 'Married', 'C', 5000, '555-0110', 'bad@example.com',
        '10 Test St', '00000', 'Testville', @state);
    PRINT 'FAIL  N1: gender ''X'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N1: gender ''X'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N2: year of birth below range (CK_CUSTOMER_YOB)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 11, 'Bad', 'TooOld', 'F', 1899, 'Married', 'C', 5000, '555-0111', 'bad@example.com',
        '11 Test St', '00000', 'Testville', @state);
    PRINT 'FAIL  N2: year of birth 1899 was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N2: year of birth 1899 rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N3: year of birth above range (CK_CUSTOMER_YOB)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 12, 'Bad', 'Future', 'M', 2027, 'Single', 'C', 5000, '555-0112', 'bad@example.com',
        '12 Test St', '00000', 'Testville', @state);
    PRINT 'FAIL  N3: year of birth 2027 was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N3: year of birth 2027 rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N4: marital status not in the domain (CK_CUSTOMER_MARITAL)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 13, 'Bad', 'Marital', 'F', 1985, 'Engaged', 'C', 5000, '555-0113', 'bad@example.com',
        '13 Test St', '00000', 'Testville', @state);
    PRINT 'FAIL  N4: marital status ''Engaged'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N4: marital status ''Engaged'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N5: un-cleaned source spelling (CK_CUSTOMER_MARITAL)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 14, 'Bad', 'Spelling', 'M', 1985, 'Divorc.', 'C', 5000, '555-0114', 'bad@example.com',
        '14 Test St', '00000', 'Testville', @state);
    PRINT 'FAIL  N5: marital status ''Divorc.'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N5: marital status ''Divorc.'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N6: blank marital status instead of NULL (CK_CUSTOMER_MARITAL)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 15, 'Bad', 'Blank', 'F', 1985, '', 'C', 5000, '555-0115', 'bad@example.com',
        '15 Test St', '00000', 'Testville', @state);
    PRINT 'FAIL  N6: blank marital status was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N6: blank marital status rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N7: income level outside A-L (CK_CUSTOMER_INCOME)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 16, 'Bad', 'Income', 'M', 1985, 'Single', 'M', 5000, '555-0116', 'bad@example.com',
        '16 Test St', '00000', 'Testville', @state);
    PRINT 'FAIL  N7: income level ''M'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N7: income level ''M'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N8: credit limit of zero (CK_CUSTOMER_CREDIT)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 17, 'Bad', 'ZeroCredit', 'F', 1985, 'Single', 'C', 0, '555-0117', 'bad@example.com',
        '17 Test St', '00000', 'Testville', @state);
    PRINT 'FAIL  N8: credit limit 0 was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N8: credit limit 0 rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N9: negative credit limit (CK_CUSTOMER_CREDIT)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 18, 'Bad', 'NegCredit', 'M', 1985, 'Single', 'C', -500, '555-0118', 'bad@example.com',
        '18 Test St', '00000', 'Testville', @state);
    PRINT 'FAIL  N9: credit limit -500 was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N9: credit limit -500 rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N10: state/province that does not exist (FK_CUSTOMER_STATE_PROVINCE)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 19, 'Bad', 'Orphan', 'F', 1985, 'Single', 'C', 5000, '555-0119', 'bad@example.com',
        '19 Test St', '00000', 'Testville', 'Nowhere Province');
    PRINT 'FAIL  N10: unknown state/province was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N10: unknown state/province rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N11: duplicate primary key (PK_CUSTOMER)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@existing_id, 'Bad', 'Duplicate', 'M', 1985, 'Single', 'C', 5000, '555-0120', 'bad@example.com',
        '20 Test St', '00000', 'Testville', @state);
    PRINT 'FAIL  N11: duplicate CUST_ID was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N11: duplicate CUST_ID rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N12: NULL last name (NOT NULL)
BEGIN TRY
    INSERT INTO CUSTOMER (CUST_ID, CUST_FIRST_NAME, CUST_LAST_NAME, CUST_GENDER, CUST_YEAR_OF_BIRTH,
        CUST_MARITAL_STATUS, CUST_INCOME_LEVEL, CUST_CREDIT_LIMIT, CUST_MAIN_PHONE_NUMBER, CUST_EMAIL,
        CUST_STREET_ADDRESS, CUST_POSTAL_CODE, CUST_CITY, CUST_STATE_PROVINCE)
    VALUES (@id + 21, 'Bad', NULL, 'F', 1985, 'Single', 'C', 5000, '555-0121', 'bad@example.com',
        '21 Test St', '00000', 'Testville', @state);
    PRINT 'FAIL  N12: NULL CUST_LAST_NAME was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N12: NULL CUST_LAST_NAME rejected -> ' + ERROR_MESSAGE();
END CATCH;

IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT '--- Rolled back ---';
