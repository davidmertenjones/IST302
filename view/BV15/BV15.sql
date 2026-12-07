-- BV15: Discount and discount rate for every sale (U01 Sales Manager, U02 Accountant / Finance User)
CREATE OR ALTER VIEW dbo.BV15_Actual_Discount_Discount_Rate
AS
SELECT
    s.SALESTRANS_ID,
    s.QUANTITY_SOLD,
    s.UNIT_PRICE,
    s.PROD_ID,
    p.PROD_LIST_PRICE,
    s.UNIT_PRICE * s.QUANTITY_SOLD                             AS AMOUNT_SOLD,
    p.PROD_LIST_PRICE - s.UNIT_PRICE                           AS DISCOUNT,
    CAST((p.PROD_LIST_PRICE - s.UNIT_PRICE) * 100 / p.PROD_LIST_PRICE AS DECIMAL(5,2)) AS DISCOUNT_RATE
FROM dbo.SALES_TRANSACTION AS s
JOIN dbo.PRODUCT           AS p ON p.PROD_ID = s.PROD_ID;
GO

SELECT * FROM dbo.BV15_Actual_Discount_Discount_Rate ORDER BY DISCOUNT_RATE DESC;
