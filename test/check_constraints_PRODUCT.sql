SET NOCOUNT ON;
SET XACT_ABORT OFF;
BEGIN TRANSACTION;

DECLARE @id          INT = (SELECT ISNULL(MAX(PROD_ID), 0) + 1 FROM PRODUCT);  -- unused ID
DECLARE @existing_id INT = (SELECT MIN(PROD_ID) FROM PRODUCT);                -- loaded ID

/* ---------------- Positive tests ---------------- */

-- P1: fully valid product
BEGIN TRY
    INSERT INTO PRODUCT (PROD_ID, PROD_DESC, PROD_CATEGORY, PROD_SUBCATEGORY, PROD_LIST_PRICE,
        PROD_WEIGHT_CLASS, PROD_UNIT_OF_MEASURE, PROD_PACK_SIZE)
    VALUES (@id, 'Test 24-inch Monitor', 'Peripherals and Accessories', 'Monitors', 199.99, 1, 'U', 'P');
    PRINT 'PASS  P1: valid product accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P1: valid product rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- P2: 'Accessories' under 'Software/Other' (subcategory does not fix the category)
BEGIN TRY
    INSERT INTO PRODUCT (PROD_ID, PROD_DESC, PROD_CATEGORY, PROD_SUBCATEGORY, PROD_LIST_PRICE,
        PROD_WEIGHT_CLASS, PROD_UNIT_OF_MEASURE, PROD_PACK_SIZE)
    VALUES (@id + 1, 'Test Software Accessory', 'Software/Other', 'Accessories', 19.99, 1, 'U', 'P');
    PRINT 'PASS  P2: Accessories under Software/Other accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P2: Accessories under Software/Other rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- P3: boundary values (smallest positive price, weight class 4)
BEGIN TRY
    INSERT INTO PRODUCT (PROD_ID, PROD_DESC, PROD_CATEGORY, PROD_SUBCATEGORY, PROD_LIST_PRICE,
        PROD_WEIGHT_CLASS, PROD_UNIT_OF_MEASURE, PROD_PACK_SIZE)
    VALUES (@id + 2, 'Test Boundary Product', 'Hardware', 'Desktop PCs', 0.01, 4, 'U', 'P');
    PRINT 'PASS  P3: boundary values accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P3: boundary values rejected -> ' + ERROR_MESSAGE();
END CATCH;

/* ---------------- Negative tests ---------------- */

-- N1: category not in the domain (CK_PRODUCT_CATEGORY)
BEGIN TRY
    INSERT INTO PRODUCT (PROD_ID, PROD_DESC, PROD_CATEGORY, PROD_SUBCATEGORY, PROD_LIST_PRICE,
        PROD_WEIGHT_CLASS, PROD_UNIT_OF_MEASURE, PROD_PACK_SIZE)
    VALUES (@id + 10, 'Bad Category', 'Toys', 'Monitors', 50.00, 1, 'U', 'P');
    PRINT 'FAIL  N1: category ''Toys'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N1: category ''Toys'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N2: subcategory not in the domain (CK_PRODUCT_SUBCATEGORY)
BEGIN TRY
    INSERT INTO PRODUCT (PROD_ID, PROD_DESC, PROD_CATEGORY, PROD_SUBCATEGORY, PROD_LIST_PRICE,
        PROD_WEIGHT_CLASS, PROD_UNIT_OF_MEASURE, PROD_PACK_SIZE)
    VALUES (@id + 11, 'Bad Subcategory', 'Electronics', 'Drones', 50.00, 1, 'U', 'P');
    PRINT 'FAIL  N2: subcategory ''Drones'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N2: subcategory ''Drones'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N3: list price of zero (CK_PRODUCT_LIST_PRICE)
BEGIN TRY
    INSERT INTO PRODUCT (PROD_ID, PROD_DESC, PROD_CATEGORY, PROD_SUBCATEGORY, PROD_LIST_PRICE,
        PROD_WEIGHT_CLASS, PROD_UNIT_OF_MEASURE, PROD_PACK_SIZE)
    VALUES (@id + 12, 'Zero Price', 'Photo', 'Cameras', 0.00, 1, 'U', 'P');
    PRINT 'FAIL  N3: list price 0 was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N3: list price 0 rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N4: negative list price (CK_PRODUCT_LIST_PRICE)
BEGIN TRY
    INSERT INTO PRODUCT (PROD_ID, PROD_DESC, PROD_CATEGORY, PROD_SUBCATEGORY, PROD_LIST_PRICE,
        PROD_WEIGHT_CLASS, PROD_UNIT_OF_MEASURE, PROD_PACK_SIZE)
    VALUES (@id + 13, 'Negative Price', 'Photo', 'Cameras', -10.00, 1, 'U', 'P');
    PRINT 'FAIL  N4: list price -10 was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N4: list price -10 rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N5: weight class outside 1-4 (CK_PRODUCT_WEIGHT)
BEGIN TRY
    INSERT INTO PRODUCT (PROD_ID, PROD_DESC, PROD_CATEGORY, PROD_SUBCATEGORY, PROD_LIST_PRICE,
        PROD_WEIGHT_CLASS, PROD_UNIT_OF_MEASURE, PROD_PACK_SIZE)
    VALUES (@id + 14, 'Bad Weight', 'Hardware', 'Portable PCs', 999.00, 5, 'U', 'P');
    PRINT 'FAIL  N5: weight class 5 was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N5: weight class 5 rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N6: unit of measure other than 'U' (CK_PRODUCT_UOM)
BEGIN TRY
    INSERT INTO PRODUCT (PROD_ID, PROD_DESC, PROD_CATEGORY, PROD_SUBCATEGORY, PROD_LIST_PRICE,
        PROD_WEIGHT_CLASS, PROD_UNIT_OF_MEASURE, PROD_PACK_SIZE)
    VALUES (@id + 15, 'Bad UOM', 'Hardware', 'Portable PCs', 999.00, 1, 'K', 'P');
    PRINT 'FAIL  N6: unit of measure ''K'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N6: unit of measure ''K'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N7: pack size other than 'P' (CK_PRODUCT_PACK)
BEGIN TRY
    INSERT INTO PRODUCT (PROD_ID, PROD_DESC, PROD_CATEGORY, PROD_SUBCATEGORY, PROD_LIST_PRICE,
        PROD_WEIGHT_CLASS, PROD_UNIT_OF_MEASURE, PROD_PACK_SIZE)
    VALUES (@id + 16, 'Bad Pack', 'Hardware', 'Portable PCs', 999.00, 1, 'U', 'X');
    PRINT 'FAIL  N7: pack size ''X'' was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N7: pack size ''X'' rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N8: NULL description (NOT NULL)
BEGIN TRY
    INSERT INTO PRODUCT (PROD_ID, PROD_DESC, PROD_CATEGORY, PROD_SUBCATEGORY, PROD_LIST_PRICE,
        PROD_WEIGHT_CLASS, PROD_UNIT_OF_MEASURE, PROD_PACK_SIZE)
    VALUES (@id + 17, NULL, 'Hardware', 'Portable PCs', 999.00, 1, 'U', 'P');
    PRINT 'FAIL  N8: NULL PROD_DESC was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N8: NULL PROD_DESC rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N9: duplicate primary key (PK_PRODUCT)
BEGIN TRY
    INSERT INTO PRODUCT (PROD_ID, PROD_DESC, PROD_CATEGORY, PROD_SUBCATEGORY, PROD_LIST_PRICE,
        PROD_WEIGHT_CLASS, PROD_UNIT_OF_MEASURE, PROD_PACK_SIZE)
    VALUES (@existing_id, 'Duplicate Product', 'Hardware', 'Portable PCs', 999.00, 1, 'U', 'P');
    PRINT 'FAIL  N9: duplicate PROD_ID was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N9: duplicate PROD_ID rejected -> ' + ERROR_MESSAGE();
END CATCH;

IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT '--- Rolled back ---';
