-- Read
SELECT * FROM dbo.BV04_Record_Payment;

/* ===================== S0: baseline (primary keys only) ===================== */

-- "root SELECT" Estimated Subtree Cost: 3.23492

/* ===================== S1-S3: not applicable ================================ */
-- No join, no WHERE and no sort; the view returns every column, so a
-- covering index would duplicate the whole table.
