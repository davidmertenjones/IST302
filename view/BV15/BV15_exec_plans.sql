SELECT * FROM dbo.BV15_Actual_Discount_Discount_Rate ORDER BY DISCOUNT_RATE DESC;

/* ===================== S0: baseline (primary keys only) ===================== */

-- "root SELECT" Estimated Subtree Cost: 10.6402

/* ===================== S1: one index per join column ======================== */
CREATE NONCLUSTERED INDEX IX_S1_SALES_PROD_ID ON dbo.SALES_TRANSACTION (PROD_ID);

-- "root SELECT" Estimated Subtree Cost: 34.8696

/* ===================== S2: S1 + one index per WHERE column ================== */
-- No WHERE clause, so S2 = S1.

-- "root SELECT" Estimated Subtree Cost: 34.8696

/* ===================== S3: composite / covering ============================= */
DROP INDEX IF EXISTS IX_S1_SALES_PROD_ID ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_PROD_COVER
    ON dbo.SALES_TRANSACTION (PROD_ID)
    INCLUDE (QUANTITY_SOLD, UNIT_PRICE);

-- "root SELECT" Estimated Subtree Cost: 32.1754

/* ===================== Clean up ===================== */
DROP INDEX IF EXISTS IX_S3_SALES_PROD_COVER ON dbo.SALES_TRANSACTION;
