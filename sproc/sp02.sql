-- SP02: Delete products that have never been sold (U04 Inventory / Product Manager) - supports BQ08
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE SP02_Delete_Unsold_Products
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @removed INT;

    -- Delete only products with no sales; returns the deleted rows
    DELETE FROM PRODUCT
    OUTPUT deleted.PROD_ID, deleted.PROD_DESC, deleted.PROD_CATEGORY
    WHERE NOT EXISTS (
        SELECT 1
        FROM SALES_TRANSACTION AS s
        WHERE s.PROD_ID = PRODUCT.PROD_ID);

    SET @removed = @@ROWCOUNT;
    PRINT CAST(@removed AS VARCHAR(10)) + ' product(s) removed.';
END;
GO

BEGIN TRANSACTION;

-- How many products are currently unsold?
SELECT COUNT(*) AS UNSOLD_BEFORE
FROM PRODUCT p
WHERE NOT EXISTS (SELECT 1 FROM SALES_TRANSACTION s WHERE s.PROD_ID = p.PROD_ID);

-- Add a product that has never been sold
INSERT INTO PRODUCT (PROD_ID, PROD_DESC, PROD_CATEGORY, PROD_SUBCATEGORY, PROD_LIST_PRICE,
                     PROD_WEIGHT_CLASS, PROD_UNIT_OF_MEASURE, PROD_PACK_SIZE)
SELECT MAX(PROD_ID) + 1, 'Test Unsold Product', 'Hardware', 'Desktop PCs', 499.00, 1, 'U', 'P'
FROM PRODUCT;

EXEC SP02_Delete_Unsold_Products;   -- should remove the test product (plus any real unsold ones)

ROLLBACK TRANSACTION;               -- undo everything
