SET NOCOUNT ON;
SET XACT_ABORT OFF;
BEGIN TRANSACTION;

DECLARE @new_id      INT = (SELECT ISNULL(MAX(COUNTRY_ID), 0) + 1 FROM COUNTRY);  -- unused ID
DECLARE @existing_id INT = (SELECT MIN(COUNTRY_ID) FROM COUNTRY);                -- loaded ID

/* ---------------- Positive tests ---------------- */

-- P1: valid country in an existing subregion
BEGIN TRY
    INSERT INTO COUNTRY (COUNTRY_ID, COUNTRY_NAME, COUNTRY_SUBREGION)
    VALUES (@new_id, 'Test Country', 'East Asia');
    PRINT 'PASS  P1: valid country accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P1: valid country rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- P2: second valid country in a different subregion
BEGIN TRY
    INSERT INTO COUNTRY (COUNTRY_ID, COUNTRY_NAME, COUNTRY_SUBREGION)
    VALUES (@new_id + 1, 'Test Country 2', 'Australia');
    PRINT 'PASS  P2: valid country accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P2: valid country rejected -> ' + ERROR_MESSAGE();
END CATCH;

/* ---------------- Negative tests ---------------- */

-- N1: duplicate primary key (PK_COUNTRY)
BEGIN TRY
    INSERT INTO COUNTRY (COUNTRY_ID, COUNTRY_NAME, COUNTRY_SUBREGION)
    VALUES (@existing_id, 'Duplicate Country', 'East Asia');
    PRINT 'FAIL  N1: duplicate COUNTRY_ID was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N1: duplicate COUNTRY_ID rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N2: subregion that does not exist (FK_COUNTRY_SUBREGION)
BEGIN TRY
    INSERT INTO COUNTRY (COUNTRY_ID, COUNTRY_NAME, COUNTRY_SUBREGION)
    VALUES (@new_id + 2, 'Atlantis', 'Lost Continent');
    PRINT 'FAIL  N2: unknown subregion was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N2: unknown subregion rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N3: NULL country name (NOT NULL)
BEGIN TRY
    INSERT INTO COUNTRY (COUNTRY_ID, COUNTRY_NAME, COUNTRY_SUBREGION)
    VALUES (@new_id + 3, NULL, 'East Asia');
    PRINT 'FAIL  N3: NULL COUNTRY_NAME was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N3: NULL COUNTRY_NAME rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N4: NULL subregion (NOT NULL)
BEGIN TRY
    INSERT INTO COUNTRY (COUNTRY_ID, COUNTRY_NAME, COUNTRY_SUBREGION)
    VALUES (@new_id + 4, 'No Subregion', NULL);
    PRINT 'FAIL  N4: NULL COUNTRY_SUBREGION was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N4: NULL COUNTRY_SUBREGION rejected -> ' + ERROR_MESSAGE();
END CATCH;

IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT '--- Rolled back ---';
