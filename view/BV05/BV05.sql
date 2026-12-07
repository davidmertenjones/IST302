-- BV05: Number of sales per promotion, including promotions with no sales (U03 Marketing Manager)
CREATE OR ALTER VIEW BV05_Promotion_Sales
AS
SELECT
    p.PROMO_ID,
    p.PROMO_NAME,
    COUNT(s.SALESTRANS_ID) AS TRANSACTIONS
FROM PROMOTION AS p
LEFT JOIN SALES_TRANSACTION AS s ON s.PROMO_ID = p.PROMO_ID
GROUP BY p.PROMO_ID, p.PROMO_NAME;
GO

SELECT * FROM BV05_Promotion_Sales ORDER BY TRANSACTIONS DESC;

-- Promotions that generated no sales:
SELECT * FROM BV05_Promotion_Sales WHERE TRANSACTIONS = 0;
