SELECT * FROM dbo.BV06_Products_Stopped_Selling;

/* ===================== S0: baseline (primary keys only) ===================== */

-- "root SELECT" Estimated Subtree Cost: 4.2614

/* ===================== S1: one index per join column ======================== */
-- No joins, so S1 = S0.

-- "root SELECT" Estimated Subtree Cost: 4.2614

/* ===================== S2: S1 + one index per WHERE column ================== */
CREATE NONCLUSTERED INDEX IX_S2_SALES_SALE_DATE ON dbo.SALES_TRANSACTION (SALE_DATE);

-- "root SELECT" Estimated Subtree Cost: 4.24679

/* ===================== S3a: composite, date first =========================== */
DROP INDEX IF EXISTS IX_S2_SALES_SALE_DATE ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_DATE_PROD
    ON dbo.SALES_TRANSACTION (SALE_DATE, PROD_ID);

-- "root SELECT" Estimated Subtree Cost: 0.887616

/* ===================== S3b: composite, product first ======================== */
DROP INDEX IF EXISTS IX_S3_SALES_DATE_PROD ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_PROD_DATE
    ON dbo.SALES_TRANSACTION (PROD_ID, SALE_DATE);

-- "root SELECT" Estimated Subtree Cost: 1.9895

/* ===================== Clean up ===================== */
DROP INDEX IF EXISTS IX_S3_SALES_PROD_DATE ON dbo.SALES_TRANSACTION;
