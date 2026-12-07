SELECT * FROM dbo.BV14_Promotion_Performance_Cost ORDER BY TOTAL_REVENUE DESC;

/* ===================== S0: baseline (primary keys only) ===================== */

-- "root SELECT" Estimated Subtree Cost: 4.23543

/* ===================== S1: one index per join column ======================== */
CREATE NONCLUSTERED INDEX IX_S1_SALES_PROMO_ID          ON dbo.SALES_TRANSACTION (PROMO_ID);
CREATE NONCLUSTERED INDEX IX_S1_PROMOTION_SUBCATEGORY   ON dbo.PROMOTION (PROMO_SUBCATEGORY);

-- "root SELECT" Estimated Subtree Cost: 4.25093

/* ===================== S2: S1 + one index per WHERE column ================== */
-- (keep all S1 indexes)
CREATE NONCLUSTERED INDEX IX_S2_SALES_SALE_DATE ON dbo.SALES_TRANSACTION (SALE_DATE);

-- "root SELECT" Estimated Subtree Cost: 4.25396

/* ===================== S3a: composite, date first =========================== */
DROP INDEX IF EXISTS IX_S1_SALES_PROMO_ID        ON dbo.SALES_TRANSACTION;
DROP INDEX IF EXISTS IX_S1_PROMOTION_SUBCATEGORY ON dbo.PROMOTION;
DROP INDEX IF EXISTS IX_S2_SALES_SALE_DATE       ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_DATE_PROMO
    ON dbo.SALES_TRANSACTION (SALE_DATE, PROMO_ID)
    INCLUDE (QUANTITY_SOLD, UNIT_PRICE);

-- "root SELECT" Estimated Subtree Cost: 1.47866

/* ===================== S3b: composite, promotion first ====================== */
DROP INDEX IF EXISTS IX_S3_SALES_DATE_PROMO ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_PROMO_DATE
    ON dbo.SALES_TRANSACTION (PROMO_ID, SALE_DATE)
    INCLUDE (QUANTITY_SOLD, UNIT_PRICE);

-- "root SELECT" Estimated Subtree Cost: 2.73252

/* ===================== Clean up ===================== */
DROP INDEX IF EXISTS IX_S3_SALES_PROMO_DATE ON dbo.SALES_TRANSACTION;
