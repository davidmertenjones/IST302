SELECT * FROM dbo.BV01_MultiChannel_Customers;

/* ===================== S0: baseline (primary keys only) ===================== */

-- "root SELECT" Estimated Subtree Cost: 7.24675

/* ===================== S1: one index per join column ======================== */
CREATE NONCLUSTERED INDEX IX_S1_SALES_CUST_ID ON dbo.SALES_TRANSACTION (CUST_ID);

-- "root SELECT" Estimated Subtree Cost: 8.61219

/* ===================== S2: S1 + one index per WHERE column ================== */
-- (keep IX_S1_SALES_CUST_ID)
CREATE NONCLUSTERED INDEX IX_S2_SALES_CHANNEL_ID ON dbo.SALES_TRANSACTION (CHANNEL_ID);
CREATE NONCLUSTERED INDEX IX_S2_SALES_SALE_DATE  ON dbo.SALES_TRANSACTION (SALE_DATE);

-- "root SELECT" Estimated Subtree Cost: 8.61283

/* ===================== S3: one composite index on the same columns ========== */
DROP INDEX IF EXISTS IX_S1_SALES_CUST_ID    ON dbo.SALES_TRANSACTION;
DROP INDEX IF EXISTS IX_S2_SALES_CHANNEL_ID ON dbo.SALES_TRANSACTION;
DROP INDEX IF EXISTS IX_S2_SALES_SALE_DATE  ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_CHANNEL_DATE_CUST
    ON dbo.SALES_TRANSACTION (CHANNEL_ID, SALE_DATE, CUST_ID);

-- "root SELECT" Estimated Subtree Cost: 2.34483

/* ===================== Clean up ===================== */
DROP INDEX IF EXISTS IX_S3_SALES_CHANNEL_DATE_CUST ON dbo.SALES_TRANSACTION;
