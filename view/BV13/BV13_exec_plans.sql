SELECT * FROM dbo.BV13_Revenue_By_ChannelClass_Month ORDER BY CHANNEL_CLASS, SALE_MONTH;

/* ===================== S0: baseline (primary keys only) ===================== */

-- "root SELECT" Estimated Subtree Cost: 4.71828

/* ===================== S1: one index per join column ======================== */
CREATE NONCLUSTERED INDEX IX_S1_SALES_CHANNEL_ID ON dbo.SALES_TRANSACTION (CHANNEL_ID);

-- "root SELECT" Estimated Subtree Cost: 4.71828

/* ===================== S2: S1 + one index per WHERE column ================== */
-- (keep IX_S1_SALES_CHANNEL_ID)
CREATE NONCLUSTERED INDEX IX_S2_SALES_SALE_DATE ON dbo.SALES_TRANSACTION (SALE_DATE);

-- "root SELECT" Estimated Subtree Cost: 4.73676

/* ===================== S3a: composite, date first =========================== */
DROP INDEX IF EXISTS IX_S1_SALES_CHANNEL_ID ON dbo.SALES_TRANSACTION;
DROP INDEX IF EXISTS IX_S2_SALES_SALE_DATE  ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_DATE_CHAN
    ON dbo.SALES_TRANSACTION (SALE_DATE, CHANNEL_ID)
    INCLUDE (QUANTITY_SOLD, UNIT_PRICE);

-- "root SELECT" Estimated Subtree Cost: 1.8736

/* ===================== S3b: composite, channel first ======================== */
DROP INDEX IF EXISTS IX_S3_SALES_DATE_CHAN ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_CHAN_DATE
    ON dbo.SALES_TRANSACTION (CHANNEL_ID, SALE_DATE)
    INCLUDE (QUANTITY_SOLD, UNIT_PRICE);

-- "root SELECT" Estimated Subtree Cost: 2.89071

/* ===================== Clean up ===================== */
DROP INDEX IF EXISTS IX_S3_SALES_CHAN_DATE ON dbo.SALES_TRANSACTION;
