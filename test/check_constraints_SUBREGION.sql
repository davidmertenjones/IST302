SET NOCOUNT ON;
SET XACT_ABORT OFF;
BEGIN TRANSACTION;

/* ---------------- Positive tests ---------------- */

-- P1: region changed to another valid region
BEGIN TRY
    UPDATE SUBREGION SET COUNTRY_REGION = 'Europe'
    WHERE COUNTRY_SUBREGION = 'East Asia';
    PRINT 'PASS  P1: valid region ''Europe'' accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P1: valid region rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- P2: region set to its correct value
BEGIN TRY
    UPDATE SUBREGION SET COUNTRY_REGION = 'Oceania'
    WHERE COUNTRY_SUBREGION = 'Australia';
    PRINT 'PASS  P2: valid region ''Oceania'' accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P2: valid region rejected -> ' + ERROR_MESSAGE();
END CATCH;

/* ---------------- Negative tests ---------------- */

-- N1: subregion name not in the domain (CK_SUBREGION_NAME)
BEGIN TRY
    INSERT INTO SUBREGION (COUNTRY_SUBREGION, COUNTRY_REGION) VALUES ('Central Asia', 'Asia');
    PRINT 'FAIL  N1: invalid subregion ''Central Asia'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N1: invalid subregion rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N2: region not in the domain (CK_SUBREGION_REGION)
BEGIN TRY
    UPDATE SUBREGION SET COUNTRY_REGION = 'Antarctica'
    WHERE COUNTRY_SUBREGION = 'East Asia';
    PRINT 'FAIL  N2: invalid region ''Antarctica'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N2: invalid region rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N3: duplicate primary key (PK_SUBREGION)
BEGIN TRY
    INSERT INTO SUBREGION (COUNTRY_SUBREGION, COUNTRY_REGION) VALUES ('East Asia', 'Asia');
    PRINT 'FAIL  N3: duplicate subregion was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N3: duplicate subregion rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N4: NULL region (NOT NULL)
BEGIN TRY
    UPDATE SUBREGION SET COUNTRY_REGION = NULL
    WHERE COUNTRY_SUBREGION = 'East Asia';
    PRINT 'FAIL  N4: NULL region was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N4: NULL region rejected -> ' + ERROR_MESSAGE();
END CATCH;

IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT '--- Rolled back ---';
