SELECT * FROM dbo.BV03_Customer_Late_Payment_Status
ORDER BY DAYS_TO_PAY DESC;

/* ===================== S0: baseline (primary keys only) ===================== */

-- "root SELECT" Estimated Subtree Cost: 6.09053

/* ===================== S1: one index per join column ======================== */
CREATE NONCLUSTERED INDEX IX_S1_SALES_CUST_ID ON dbo.SALES_TRANSACTION (CUST_ID);

-- "root SELECT" Estimated Subtree Cost: 13.925

/* ===================== S2: S1 + one index per WHERE column ================== */
-- (keep IX_S1_SALES_CUST_ID)
CREATE NONCLUSTERED INDEX IX_S2_SALES_SALE_DATE    ON dbo.SALES_TRANSACTION (SALE_DATE);
CREATE NONCLUSTERED INDEX IX_S2_SALES_PAYMENT_DATE ON dbo.SALES_TRANSACTION (PAYMENT_DATE);

-- "root SELECT" Estimated Subtree Cost: 13.925

/* ===================== S3: composite indexes on the same columns ============ */
DROP INDEX IF EXISTS IX_S1_SALES_CUST_ID      ON dbo.SALES_TRANSACTION;
DROP INDEX IF EXISTS IX_S2_SALES_SALE_DATE    ON dbo.SALES_TRANSACTION;
DROP INDEX IF EXISTS IX_S2_SALES_PAYMENT_DATE ON dbo.SALES_TRANSACTION;

CREATE NONCLUSTERED INDEX IX_S3_SALES_CUST_SALE_PAY
    ON dbo.SALES_TRANSACTION (CUST_ID, SALE_DATE, PAYMENT_DATE);
CREATE NONCLUSTERED INDEX IX_S3_CUSTOMER_CUST_NAME
    ON dbo.CUSTOMER (CUST_ID) INCLUDE (CUST_FIRST_NAME, CUST_LAST_NAME);

-- "root SELECT" Estimated Subtree Cost: 11.6555

/* ===================== Clean up ===================== */
DROP INDEX IF EXISTS IX_S3_SALES_CUST_SALE_PAY ON dbo.SALES_TRANSACTION;
DROP INDEX IF EXISTS IX_S3_CUSTOMER_CUST_NAME  ON dbo.CUSTOMER;
