-- SP01: Extend a promotion's end date (U03 Marketing Manager) - supports BQ06
CREATE OR ALTER PROCEDURE SP01_Extend_Promotion
    @PromoId INT,
    @Days    INT = 14
AS
BEGIN
    SET NOCOUNT ON;

    -- Days must be a positive number
    IF @Days IS NULL OR @Days <= 0
        THROW 50001, 'Days must be greater than 0.', 1;

    -- Promotion must exist and must not be the NO PROMOTION placeholder
    IF NOT EXISTS (
        SELECT 1
        FROM PROMOTION AS p
        JOIN PROMO_SUBCATEGORY AS ps ON ps.PROMO_SUBCATEGORY = p.PROMO_SUBCATEGORY
        WHERE p.PROMO_ID = @PromoId
          AND ps.PROMO_CATEGORY != 'NO PROMOTION')
        THROW 50002, 'Promotion not found, or it is the NO PROMOTION placeholder.', 1;

    -- Extend the end date and return the before/after values
    UPDATE PROMOTION
    SET    PROMO_END_DATE = DATEADD(DAY, @Days, PROMO_END_DATE)
    OUTPUT inserted.PROMO_ID,
           inserted.PROMO_NAME,
           inserted.PROMO_BEGIN_DATE,
           deleted.PROMO_END_DATE  AS OLD_END_DATE,
           inserted.PROMO_END_DATE AS NEW_END_DATE
    WHERE  PROMO_ID = @PromoId;
END;
GO

BEGIN TRANSACTION;

DECLARE @id INT = (
    SELECT MIN(p.PROMO_ID)
    FROM PROMOTION p
    JOIN PROMO_SUBCATEGORY ps ON ps.PROMO_SUBCATEGORY = p.PROMO_SUBCATEGORY
    WHERE ps.PROMO_CATEGORY <> 'NO PROMOTION');

EXEC SP01_Extend_Promotion @PromoId = @id;               -- should extend by 14 days
EXEC SP01_Extend_Promotion @PromoId = @id, @Days = 30;   -- should extend by 30 more
BEGIN TRY EXEC SP01_Extend_Promotion @PromoId = @id, @Days = 0; END TRY
BEGIN CATCH PRINT ERROR_MESSAGE(); END CATCH;            -- should be refused
BEGIN TRY EXEC SP01_Extend_Promotion @PromoId = -1; END TRY
BEGIN CATCH PRINT ERROR_MESSAGE(); END CATCH;            -- should be refused

ROLLBACK TRANSACTION;   -- undo the test changes
