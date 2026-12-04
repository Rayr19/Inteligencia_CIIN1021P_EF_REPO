CREATE OR ALTER FUNCTION dbo.fn_total_atenciones_periodo
(
    @anio INT,
    @mes INT
)
RETURNS INT
AS
BEGIN
    DECLARE @total INT;

    SELECT @total = SUM(atenciones)
    FROM dbo.atenciones_sis_la_libertad
    WHERE anio = @anio
      AND mes = @mes;

    RETURN ISNULL(@total, 0);
END;
GO