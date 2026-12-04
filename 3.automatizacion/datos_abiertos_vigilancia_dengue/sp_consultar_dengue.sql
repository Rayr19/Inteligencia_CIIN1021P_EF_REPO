CREATE OR ALTER PROCEDURE dbo.sp_consultar_dengue
    @filtro VARCHAR(100) = ''
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        departamento,
        provincia,
        distrito,
        localidad,
        enfermedad,
        ano,
        semana,
        diagnostic,
        tipo_dx,
        diresa,
        ubigeo,
        localcod,
        edad,
        tipo_edad,
        sexo
    FROM dbo.T_Dengue
    WHERE @filtro = ''
       OR departamento LIKE '%' + @filtro + '%'
       OR provincia LIKE '%' + @filtro + '%'
       OR distrito LIKE '%' + @filtro + '%'
       OR diagnostic LIKE '%' + @filtro + '%'
       OR ubigeo LIKE '%' + @filtro + '%';
END;
GO