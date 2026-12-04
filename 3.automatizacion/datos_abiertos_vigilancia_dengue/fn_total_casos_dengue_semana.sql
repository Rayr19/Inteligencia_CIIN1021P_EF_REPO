CREATE OR ALTER FUNCTION dbo.fn_total_casos_dengue_semana
(
    @ano INT,
    @semana INT
)
RETURNS INT
AS
BEGIN
    DECLARE @total INT;

    SELECT @total = COUNT(*)
    FROM dbo.T_Dengue
    WHERE ano = @ano
      AND semana = @semana;

    RETURN ISNULL(@total, 0);
END;
GO