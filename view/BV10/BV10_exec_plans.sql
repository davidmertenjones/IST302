SELECT * FROM dbo.BV10_Channels_HighValue_Q4 ORDER BY CHANNEL_ID, SALE_DATE;

/* ===================== S0: baseline (primary keys only) ===================== */

-- "root SELECT" Estimated Subtree Cost: 5.03091

/* ===================== S1: one index per join column ======================== */
CREATE NONCLUSTERED INDEX IX_S1_SALES_CHANNEL_ID ON dbo.SALES_TRANSACTION (CHANNEL_ID);

-- "root SELECT" Estimated Subtree Cost: 5.03091

/* ===================== S2: S1 + one index per WHERE column ================== */
-- (keep IX_S1_SALES_CHANNEL_ID)
-- The amount condition is a multiplication, so it can't use an index; not tested.
CREATE NONCLUSTERED INDEX IX_S2_SALES_SALE_DATE ON dbo.SALES_TRANSACTION (SALE_DATE);

-- "root SELECT" Estimated Subtree Cost: 5.19697

/* ===================== S3a: composite, date first =========================== */
DROP INDEX IF EXISTS IX_S1_SALES_CHANNEL_ID ON dbo.SALES_TRANSACTION;
DROP INDEX IF EXISTS IX_S2_SALES_SALE_DATE  ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_DATE_CHAN
    ON dbo.SALES_TRANSACTION (SALE_DATE, CHANNEL_ID)
    INCLUDE (CUST_ID, PROD_ID, QUANTITY_SOLD, UNIT_PRICE);

-- "root SELECT" Estimated Subtree Cost: 1.61433

/* ===================== S3b: composite, channel first ======================== */
DROP INDEX IF EXISTS IX_S3_SALES_DATE_CHAN ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_CHAN_DATE
    ON dbo.SALES_TRANSACTION (CHANNEL_ID, SALE_DATE)
    INCLUDE (CUST_ID, PROD_ID, QUANTITY_SOLD, UNIT_PRICE);

-- "root SELECT" Estimated Subtree Cost: 1.53992

/* ===================== Clean up ===================== */
DROP INDEX IF EXISTS IX_S3_SALES_CHAN_DATE ON dbo.SALES_TRANSACTION;
