CREATE OR ALTER PROCEDURE dbo.sp_consultar_atenciones_por_provincia
    @provincia VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        id_atencion,
        anio,
        mes,
        provincia,
        distrito,
        ipress,
        nivel_eess,
        desc_servicio,
        sexo,
        grupo_edad,
        atenciones
    FROM dbo.atenciones_sis_la_libertad
    WHERE provincia LIKE '%' + LTRIM(RTRIM(@provincia)) + '%';
END;
GO