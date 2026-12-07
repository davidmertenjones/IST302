SET NOCOUNT ON;
SET XACT_ABORT OFF;
BEGIN TRANSACTION;

/* ---------------- Positive tests ---------------- */

-- P1: category changed to another valid category
BEGIN TRY
    UPDATE PROMO_SUBCATEGORY SET PROMO_CATEGORY = 'TV' WHERE PROMO_SUBCATEGORY = 'radio commercial';
    PRINT 'PASS  P1: valid category ''TV'' accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P1: valid category rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- P2: corrected spelling 'NO PROMOTION' is a valid category value
BEGIN TRY
    UPDATE PROMO_SUBCATEGORY SET PROMO_CATEGORY = 'NO PROMOTION' WHERE PROMO_SUBCATEGORY = 'NO PROMOTION';
    PRINT 'PASS  P2: category ''NO PROMOTION'' accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P2: category ''NO PROMOTION'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

/* ---------------- Negative tests ---------------- */

-- N1: subcategory not in the domain (CK_PROMO_SUBCATEGORY_NAME)
BEGIN TRY
    INSERT INTO PROMO_SUBCATEGORY (PROMO_SUBCATEGORY, PROMO_CATEGORY) VALUES ('skywriting', 'post');
    PRINT 'FAIL  N1: subcategory ''skywriting'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N1: subcategory ''skywriting'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N2: the original source typo is blocked (CK_PROMO_SUBCATEGORY_NAME)
BEGIN TRY
    INSERT INTO PROMO_SUBCATEGORY (PROMO_SUBCATEGORY, PROMO_CATEGORY) VALUES ('NO RPOMOTION', 'NO PROMOTION');
    PRINT 'FAIL  N2: typo ''NO RPOMOTION'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N2: typo ''NO RPOMOTION'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N3: category not in the domain (CK_PROMO_SUBCATEGORY_CATEGORY)
BEGIN TRY
    UPDATE PROMO_SUBCATEGORY SET PROMO_CATEGORY = 'billboard' WHERE PROMO_SUBCATEGORY = 'freeway billboard';
    PRINT 'FAIL  N3: category ''billboard'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N3: category ''billboard'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N4: duplicate primary key (PK_PROMO_SUBCATEGORY)
BEGIN TRY
    INSERT INTO PROMO_SUBCATEGORY (PROMO_SUBCATEGORY, PROMO_CATEGORY) VALUES ('radio commercial', 'radio');
    PRINT 'FAIL  N4: duplicate subcategory was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N4: duplicate subcategory rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N5: NULL category (NOT NULL)
BEGIN TRY
    UPDATE PROMO_SUBCATEGORY SET PROMO_CATEGORY = NULL WHERE PROMO_SUBCATEGORY = 'radio commercial';
    PRINT 'FAIL  N5: NULL PROMO_CATEGORY was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N5: NULL PROMO_CATEGORY rejected -> ' + ERROR_MESSAGE();
END CATCH;

IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT '--- Rolled back ---';
