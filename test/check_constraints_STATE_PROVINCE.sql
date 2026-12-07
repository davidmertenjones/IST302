SET NOCOUNT ON;
SET XACT_ABORT OFF;
BEGIN TRANSACTION;

DECLARE @country        INT         = (SELECT MIN(COUNTRY_ID) FROM COUNTRY);
DECLARE @existing_state VARCHAR(50) = (SELECT MIN(CUST_STATE_PROVINCE) FROM STATE_PROVINCE);

/* ---------------- Positive tests ---------------- */

-- P1: valid state in an existing country
BEGIN TRY
    INSERT INTO STATE_PROVINCE (CUST_STATE_PROVINCE, COUNTRY_ID)
    VALUES ('Test Province', @country);
    PRINT 'PASS  P1: valid state/province accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P1: valid state/province rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- P2: a second state in the same country (one country, many states)
BEGIN TRY
    INSERT INTO STATE_PROVINCE (CUST_STATE_PROVINCE, COUNTRY_ID)
    VALUES ('Test Province 2', @country);
    PRINT 'PASS  P2: second state in same country accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P2: second state rejected -> ' + ERROR_MESSAGE();
END CATCH;

/* ---------------- Negative tests ---------------- */

-- N1: duplicate primary key (PK_STATE_PROVINCE)
BEGIN TRY
    INSERT INTO STATE_PROVINCE (CUST_STATE_PROVINCE, COUNTRY_ID)
    VALUES (@existing_state, @country);
    PRINT 'FAIL  N1: duplicate state/province was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N1: duplicate state/province rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N2: country that does not exist (FK_STATE_PROVINCE_COUNTRY)
BEGIN TRY
    INSERT INTO STATE_PROVINCE (CUST_STATE_PROVINCE, COUNTRY_ID)
    VALUES ('Orphan Province', -1);
    PRINT 'FAIL  N2: unknown COUNTRY_ID was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N2: unknown COUNTRY_ID rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N3: NULL country (NOT NULL)
BEGIN TRY
    INSERT INTO STATE_PROVINCE (CUST_STATE_PROVINCE, COUNTRY_ID)
    VALUES ('No Country Province', NULL);
    PRINT 'FAIL  N3: NULL COUNTRY_ID was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N3: NULL COUNTRY_ID rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N4: NULL state name (primary key column cannot be NULL)
BEGIN TRY
    INSERT INTO STATE_PROVINCE (CUST_STATE_PROVINCE, COUNTRY_ID)
    VALUES (NULL, @country);
    PRINT 'FAIL  N4: NULL CUST_STATE_PROVINCE was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N4: NULL CUST_STATE_PROVINCE rejected -> ' + ERROR_MESSAGE();
END CATCH;

IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT '--- Rolled back ---';
