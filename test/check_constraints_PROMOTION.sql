SET NOCOUNT ON;
SET XACT_ABORT OFF;
BEGIN TRANSACTION;

DECLARE @id          INT         = (SELECT ISNULL(MAX(PROMO_ID), 0) + 1 FROM PROMOTION);  -- unused ID
DECLARE @existing_id INT         = (SELECT MIN(PROMO_ID) FROM PROMOTION);                -- loaded ID
DECLARE @sub         VARCHAR(50) = 'radio commercial';                                    -- loaded subcategory

/* ---------------- Positive tests ---------------- */

-- P1: fully valid promotion
BEGIN TRY
    INSERT INTO PROMOTION (PROMO_ID, PROMO_NAME, PROMO_COST, PROMO_BEGIN_DATE, PROMO_END_DATE, PROMO_SUBCATEGORY)
    VALUES (@id, 'Test Spring Promo', 1500.00, '2014-03-01', '2014-05-31', @sub);
    PRINT 'PASS  P1: valid promotion accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P1: valid promotion rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- P2: boundary values (cost 0, one-day promotion: end = begin)
BEGIN TRY
    INSERT INTO PROMOTION (PROMO_ID, PROMO_NAME, PROMO_COST, PROMO_BEGIN_DATE, PROMO_END_DATE, PROMO_SUBCATEGORY)
    VALUES (@id + 1, 'Test One-Day Promo', 0.00, '2014-07-04', '2014-07-04', @sub);
    PRINT 'PASS  P2: cost 0 and same-day dates accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P2: boundary values rejected -> ' + ERROR_MESSAGE();
END CATCH;

/* ---------------- Negative tests ---------------- */

-- N1: end date before begin date (CK_PROMOTION_DATES)
BEGIN TRY
    INSERT INTO PROMOTION (PROMO_ID, PROMO_NAME, PROMO_COST, PROMO_BEGIN_DATE, PROMO_END_DATE, PROMO_SUBCATEGORY)
    VALUES (@id + 10, 'Backwards Promo', 500.00, '2014-06-30', '2014-06-01', @sub);
    PRINT 'FAIL  N1: end date before begin date was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N1: end date before begin date rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N2: negative cost (CK_PROMOTION_COST)
BEGIN TRY
    INSERT INTO PROMOTION (PROMO_ID, PROMO_NAME, PROMO_COST, PROMO_BEGIN_DATE, PROMO_END_DATE, PROMO_SUBCATEGORY)
    VALUES (@id + 11, 'Negative Cost Promo', -1.00, '2014-06-01', '2014-06-30', @sub);
    PRINT 'FAIL  N2: cost -1 was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N2: cost -1 rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N3: subcategory that does not exist (FK_PROMOTION_SUBCATEGORY)
BEGIN TRY
    INSERT INTO PROMOTION (PROMO_ID, PROMO_NAME, PROMO_COST, PROMO_BEGIN_DATE, PROMO_END_DATE, PROMO_SUBCATEGORY)
    VALUES (@id + 12, 'Orphan Promo', 500.00, '2014-06-01', '2014-06-30', 'skywriting');
    PRINT 'FAIL  N3: unknown subcategory was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N3: unknown subcategory rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N4: NULL promotion name (NOT NULL)
BEGIN TRY
    INSERT INTO PROMOTION (PROMO_ID, PROMO_NAME, PROMO_COST, PROMO_BEGIN_DATE, PROMO_END_DATE, PROMO_SUBCATEGORY)
    VALUES (@id + 13, NULL, 500.00, '2014-06-01', '2014-06-30', @sub);
    PRINT 'FAIL  N4: NULL PROMO_NAME was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N4: NULL PROMO_NAME rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N5: NULL begin date (NOT NULL)
BEGIN TRY
    INSERT INTO PROMOTION (PROMO_ID, PROMO_NAME, PROMO_COST, PROMO_BEGIN_DATE, PROMO_END_DATE, PROMO_SUBCATEGORY)
    VALUES (@id + 14, 'No Start Promo', 500.00, NULL, '2014-06-30', @sub);
    PRINT 'FAIL  N5: NULL PROMO_BEGIN_DATE was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N5: NULL PROMO_BEGIN_DATE rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N6: duplicate primary key (PK_PROMOTION)
BEGIN TRY
    INSERT INTO PROMOTION (PROMO_ID, PROMO_NAME, PROMO_COST, PROMO_BEGIN_DATE, PROMO_END_DATE, PROMO_SUBCATEGORY)
    VALUES (@existing_id, 'Duplicate Promo', 500.00, '2014-06-01', '2014-06-30', @sub);
    PRINT 'FAIL  N6: duplicate PROMO_ID was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N6: duplicate PROMO_ID rejected -> ' + ERROR_MESSAGE();
END CATCH;

IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT '--- Rolled back ---';
