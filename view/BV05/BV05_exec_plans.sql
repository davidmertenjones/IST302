SELECT * FROM dbo.BV05_Promotion_Sales
ORDER BY TRANSACTIONS DESC;

/* ===================== S0: baseline (primary keys only) ===================== */

-- "root SELECT" Estimated Subtree Cost: 4.47777

/* ===================== S1: one index per join column ======================== */
CREATE NONCLUSTERED INDEX IX_S1_SALES_PROMO_ID ON dbo.SALES_TRANSACTION (PROMO_ID);

-- "root SELECT" Estimated Subtree Cost: 1.6368

/* ===================== S2: S1 + one index per WHERE column ================== */
-- No WHERE clause, so S2 = S1.

-- "root SELECT" Estimated Subtree Cost: 1.6368

/* ===================== S3: composite indexes on the same columns ============ */
-- Identical to S1 due to S1 creating nonclustered on top of the clustered one auto-genearated from primary key
-- S3 = S1.

-- "root SELECT" Estimated Subtree Cost: 1.6368

/* ===================== Clean up ===================== */
DROP INDEX IF EXISTS IX_S1_SALES_PROMO_ID ON dbo.SALES_TRANSACTION;

