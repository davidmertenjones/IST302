SELECT * FROM dbo.BV09_Sales_With_Channel ORDER BY SALE_DATE, SALESTRANS_ID;

/* ===================== S0: baseline (primary keys only) ===================== */

-- "root SELECT" Estimated Subtree Cost: 6.48554

/* ===================== S1: one index per join column ======================== */
CREATE NONCLUSTERED INDEX IX_S1_SALES_CHANNEL_ID ON dbo.SALES_TRANSACTION (CHANNEL_ID);

-- "root SELECT" Estimated Subtree Cost: 16.5958

/* ===================== S2: S1 + one index per WHERE column ================== */
-- (keep IX_S1_SALES_CHANNEL_ID)
CREATE NONCLUSTERED INDEX IX_S2_SALES_SALE_DATE ON dbo.SALES_TRANSACTION (SALE_DATE);

-- "root SELECT" Estimated Subtree Cost: 16.6749

/* ===================== S3a: composite, date first =========================== */
DROP INDEX IF EXISTS IX_S1_SALES_CHANNEL_ID ON dbo.SALES_TRANSACTION;
DROP INDEX IF EXISTS IX_S2_SALES_SALE_DATE  ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_DATE_CHAN
    ON dbo.SALES_TRANSACTION (SALE_DATE, CHANNEL_ID)
    INCLUDE (CUST_ID, PROD_ID, QUANTITY_SOLD, UNIT_PRICE);

-- "root SELECT" Estimated Subtree Cost: 4.31991

/* ===================== S3b: composite, channel first ======================== */
DROP INDEX IF EXISTS IX_S3_SALES_DATE_CHAN ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_CHAN_DATE
    ON dbo.SALES_TRANSACTION (CHANNEL_ID, SALE_DATE)
    INCLUDE (CUST_ID, PROD_ID, QUANTITY_SOLD, UNIT_PRICE);

-- "root SELECT" Estimated Subtree Cost: 13.2008

/* ===================== S3c: date only as key (matches the ORDER BY) ========= */
DROP INDEX IF EXISTS IX_S3_SALES_CHAN_DATE ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_DATE_SORTED
    ON dbo.SALES_TRANSACTION (SALE_DATE)
    INCLUDE (CHANNEL_ID, CUST_ID, PROD_ID, QUANTITY_SOLD, UNIT_PRICE);

-- "root SELECT" Estimated Subtree Cost: 4.31991

/* ===================== Clean up ===================== */
DROP INDEX IF EXISTS IX_S3_SALES_DATE_SORTED ON dbo.SALES_TRANSACTION;
