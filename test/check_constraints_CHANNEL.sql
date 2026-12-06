SET NOCOUNT ON;
SET XACT_ABORT OFF;
BEGIN TRANSACTION;

DECLARE @id          INT = (SELECT ISNULL(MAX(CHANNEL_ID), 0) + 1 FROM CHANNEL);  -- unused ID
DECLARE @existing_id INT = (SELECT MIN(CHANNEL_ID) FROM CHANNEL);                -- loaded ID

/* ---------------- Positive tests ---------------- */

-- P1: valid channel
BEGIN TRY
    INSERT INTO CHANNEL (CHANNEL_ID, CHANNEL_DESC, CHANNEL_CLASS) VALUES (@id, 'Internet', 'Indirect');
    PRINT 'PASS  P1: valid channel accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P1: valid channel rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- P2: valid channel using the 'Others' class
BEGIN TRY
    INSERT INTO CHANNEL (CHANNEL_ID, CHANNEL_DESC, CHANNEL_CLASS) VALUES (@id + 1, 'Tele Sales', 'Others');
    PRINT 'PASS  P2: valid channel accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P2: valid channel rejected -> ' + ERROR_MESSAGE();
END CATCH;

/* ---------------- Negative tests ---------------- */

-- N1: description not in the domain (CK_CHANNEL_DESC)
BEGIN TRY
    INSERT INTO CHANNEL (CHANNEL_ID, CHANNEL_DESC, CHANNEL_CLASS) VALUES (@id + 10, 'Carrier Pigeon', 'Direct');
    PRINT 'FAIL  N1: description ''Carrier Pigeon'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N1: description ''Carrier Pigeon'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N2: class not in the domain (CK_CHANNEL_CLASS)
BEGIN TRY
    INSERT INTO CHANNEL (CHANNEL_ID, CHANNEL_DESC, CHANNEL_CLASS) VALUES (@id + 11, 'Catalog', 'Mixed');
    PRINT 'FAIL  N2: class ''Mixed'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N2: class ''Mixed'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N3: NULL class (NOT NULL)
BEGIN TRY
    INSERT INTO CHANNEL (CHANNEL_ID, CHANNEL_DESC, CHANNEL_CLASS) VALUES (@id + 12, 'Catalog', NULL);
    PRINT 'FAIL  N3: NULL CHANNEL_CLASS was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N3: NULL CHANNEL_CLASS rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N4: duplicate primary key (PK_CHANNEL)
BEGIN TRY
    INSERT INTO CHANNEL (CHANNEL_ID, CHANNEL_DESC, CHANNEL_CLASS) VALUES (@existing_id, 'Catalog', 'Indirect');
    PRINT 'FAIL  N4: duplicate CHANNEL_ID was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N4: duplicate CHANNEL_ID rejected -> ' + ERROR_MESSAGE();
END CATCH;

IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT '--- Rolled back ---';
