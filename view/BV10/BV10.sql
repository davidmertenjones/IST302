-- BV10: Every channel with its high-value (> 500) Q4 2014 sales, if any (U05 Executive / Senior Manager)
CREATE OR ALTER VIEW dbo.BV10_Channels_HighValue_Q4
AS
SELECT
    ch.CHANNEL_ID,
    ch.CHANNEL_DESC,
    ch.CHANNEL_CLASS,
    COUNT(s.SALESTRANS_ID) OVER (PARTITION BY ch.CHANNEL_ID) AS HIGH_VALUE_SALES_COUNT,
    s.SALESTRANS_ID,
    s.SALE_DATE,
    s.CUST_ID,
    s.PROD_ID,
    s.QUANTITY_SOLD,
    s.QUANTITY_SOLD * s.UNIT_PRICE AS AMOUNT_SOLD
FROM dbo.SALES_TRANSACTION AS s
RIGHT JOIN dbo.CHANNEL AS ch
        ON  s.CHANNEL_ID = ch.CHANNEL_ID
        AND s.QUANTITY_SOLD * s.UNIT_PRICE > 500
        AND s.SALE_DATE >= '20141001' AND s.SALE_DATE < '20150101';
GO

-- All channels with their matching sales
SELECT * FROM dbo.BV10_Channels_HighValue_Q4 ORDER BY CHANNEL_ID, SALE_DATE;

-- Channels with no high-value Q4 sales (the question BQ12 asks)
SELECT DISTINCT CHANNEL_ID, CHANNEL_DESC, CHANNEL_CLASS
FROM dbo.BV10_Channels_HighValue_Q4
WHERE HIGH_VALUE_SALES_COUNT = 0;
