CREATE OR ALTER PROCEDURE dw.sp_ejecutar_etl_datasalud
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @paso VARCHAR(100);
    DECLARE @tabla VARCHAR(100);
    DECLARE @filas INT;
    DECLARE @msg VARCHAR(500);

    BEGIN TRY

        --Limpiar hechos y dimensiones para carga limpia y repetible

        SET @paso = '00_Limpieza_DW';
        SET @tabla = 'dw.Fact_* / dw.Dim_*';

        DELETE FROM dw.Fact_Atenciones_SIS;
        DELETE FROM dw.Fact_Casos_Dengue;
        DELETE FROM dw.Dim_Tiempo;
        DELETE FROM dw.Dim_Geografia;
        DELETE FROM dw.Dim_Paciente;
        DELETE FROM dw.Dim_Diagnostico_Servicio;

        INSERT INTO dw.etl_log_ejecucion (fecha_fin, paso_etl, tabla_destino, registros_insertados, estado, mensaje)
        VALUES (SYSDATETIME(), @paso, @tabla, 0, 'OK', 'Tablas dimensionales y de hechos limpiadas antes de la carga.');

        --Cargar dw.Dim_Tiempo (desde SIS y Dengue)

        SET @paso = '01_Carga_Dim_Tiempo';
        SET @tabla = 'dw.Dim_Tiempo';

        ;WITH TiemposRaw AS (
            SELECT DISTINCT
                ISNULL(anio, 0) AS anio,
                CASE WHEN ISNULL(mes, 0) BETWEEN 1 AND 12 THEN mes ELSE 0 END AS mes,
                0 AS semana_epidem,
                CASE
                    WHEN ISNULL(mes, 0) BETWEEN 1 AND 3 THEN 1
                    WHEN ISNULL(mes, 0) BETWEEN 4 AND 6 THEN 2
                    WHEN ISNULL(mes, 0) BETWEEN 7 AND 9 THEN 3
                    WHEN ISNULL(mes, 0) BETWEEN 10 AND 12 THEN 4
                    ELSE 0
                END AS trimestre,
                CONCAT(
                    ISNULL(anio, 0), '-M',
                    RIGHT('00' + CAST(CASE WHEN ISNULL(mes, 0) BETWEEN 1 AND 12 THEN mes ELSE 0 END AS VARCHAR(2)), 2)
                ) AS periodo_etiqueta
            FROM dbo.atenciones_sis_la_libertad

            UNION

            SELECT DISTINCT
                ISNULL(ano, 0) AS anio,
                CASE
                    WHEN ISNULL(semana, 0) BETWEEN 1 AND 53 THEN
                        CASE
                            WHEN ((semana - 1) / 4) + 1 > 12 THEN 12
                            ELSE ((semana - 1) / 4) + 1
                        END
                    ELSE 0
                END AS mes,
                ISNULL(semana, 0) AS semana_epidem,
                CASE
                    WHEN ISNULL(semana, 0) BETWEEN 1 AND 13 THEN 1
                    WHEN ISNULL(semana, 0) BETWEEN 14 AND 26 THEN 2
                    WHEN ISNULL(semana, 0) BETWEEN 27 AND 39 THEN 3
                    WHEN ISNULL(semana, 0) BETWEEN 40 AND 53 THEN 4
                    ELSE 0
                END AS trimestre,
                CONCAT(
                    ISNULL(ano, 0), '-SE',
                    RIGHT('00' + CAST(ISNULL(semana, 0) AS VARCHAR(2)), 2)
                ) AS periodo_etiqueta
            FROM dbo.T_Dengue
        )
        INSERT INTO dw.Dim_Tiempo (anio, mes, trimestre, semana_epidem, periodo_etiqueta)
        SELECT anio, mes, trimestre, semana_epidem, periodo_etiqueta
        FROM TiemposRaw;

        SET @filas = @@ROWCOUNT;
        INSERT INTO dw.etl_log_ejecucion (fecha_fin, paso_etl, tabla_destino, registros_insertados, estado, mensaje)
        VALUES (SYSDATETIME(), @paso, @tabla, @filas, 'OK', 'Dimensión de tiempo cargada homologando meses SIS y semanas Dengue.');

        -- Cargar dw.Dim_Geografia

        SET @paso = '02_Carga_Dim_Geografia';
        SET @tabla = 'dw.Dim_Geografia';

        ;WITH GeoRaw AS (
            SELECT DISTINCT
                COALESCE(NULLIF(LTRIM(RTRIM(region)), ''), 'No especificado') AS departamento,
                COALESCE(NULLIF(LTRIM(RTRIM(provincia)), ''), 'No especificado') AS provincia,
                COALESCE(NULLIF(LTRIM(RTRIM(distrito)), ''), 'No especificado') AS distrito,
                COALESCE(NULLIF(LTRIM(RTRIM(ubigeo_distrito)), ''), 'No especificado') AS ubigeo
            FROM dbo.atenciones_sis_la_libertad

            UNION

            SELECT DISTINCT
                COALESCE(NULLIF(LTRIM(RTRIM(departamento)), ''), 'No especificado') AS departamento,
                COALESCE(NULLIF(LTRIM(RTRIM(provincia)), ''), 'No especificado') AS provincia,
                COALESCE(NULLIF(LTRIM(RTRIM(distrito)), ''), 'No especificado') AS distrito,
                COALESCE(NULLIF(LTRIM(RTRIM(ubigeo)), ''), 'No especificado') AS ubigeo
            FROM dbo.T_Dengue
        )
        INSERT INTO dw.Dim_Geografia (departamento, provincia, distrito, ubigeo, ambito_focalizado)
        SELECT
            departamento,
            provincia,
            distrito,
            ubigeo,
            CASE
                WHEN UPPER(provincia) IN ('PATAZ', 'SANCHEZ CARRION', 'SÁNCHEZ CARRION', 'SANCHEZ CARRIÓN', 'SÁNCHEZ CARRIÓN')
                    THEN 'Focalizado (Pataz/S. Carrión)'
                WHEN UPPER(departamento) IN ('LA LIBERTAD')
                    THEN 'Regional (La Libertad)'
                ELSE 'Otro ámbito'
            END AS ambito_focalizado
        FROM GeoRaw;

        SET @filas = @@ROWCOUNT;
        INSERT INTO dw.etl_log_ejecucion (fecha_fin, paso_etl, tabla_destino, registros_insertados, estado, mensaje)
        VALUES (SYSDATETIME(), @paso, @tabla, @filas, 'OK', 'Dimensión geográfica cargada con clasificación de ámbito focalizado.');

        --Cargar dw.Dim_Paciente

        SET @paso = '03_Carga_Dim_Paciente';
        SET @tabla = 'dw.Dim_Paciente';

        ;WITH PacRaw AS (
            SELECT DISTINCT
                COALESCE(NULLIF(LTRIM(RTRIM(sexo)), ''), 'No especificado') AS sexo,
                COALESCE(NULLIF(LTRIM(RTRIM(grupo_edad)), ''), 'No especificado') AS grupo_etario_homologado,
                'SIS grupo_edad' AS detalle_origen
            FROM dbo.atenciones_sis_la_libertad

            UNION

            SELECT DISTINCT
                COALESCE(NULLIF(LTRIM(RTRIM(sexo)), ''), 'No especificado') AS sexo,
                CASE
                    WHEN tipo_edad = 'D' THEN '00-11 Años (Niño/Lactante)'
                    WHEN tipo_edad = 'M' THEN '00-11 Años (Niño/Lactante)'
                    WHEN tipo_edad = 'A' AND edad < 12 THEN '00-11 Años (Niño)'
                    WHEN tipo_edad = 'A' AND edad BETWEEN 12 AND 17 THEN '12-17 Años (Adolescente)'
                    WHEN tipo_edad = 'A' AND edad BETWEEN 18 AND 59 THEN '18-59 Años (Adulto)'
                    WHEN tipo_edad = 'A' AND edad >= 60 THEN '60+ Años (Adulto Mayor)'
                    ELSE 'No especificado'
                END AS grupo_etario_homologado,
                CONCAT('Dengue ', COALESCE(NULLIF(tipo_edad, ''), 'N/A'), ':', CAST(ISNULL(edad, -1) AS VARCHAR(10))) AS detalle_origen
            FROM dbo.T_Dengue
        )
        INSERT INTO dw.Dim_Paciente (sexo, grupo_etario_homologado, detalle_origen)
        SELECT sexo, grupo_etario_homologado, detalle_origen
        FROM PacRaw;

        SET @filas = @@ROWCOUNT;
        INSERT INTO dw.etl_log_ejecucion (fecha_fin, paso_etl, tabla_destino, registros_insertados, estado, mensaje)
        VALUES (SYSDATETIME(), @paso, @tabla, @filas, 'OK', 'Dimensión paciente cargada homologando rangos SIS y edad/tipo_edad Dengue.');

        -- Cargar dw.Dim_Diagnostico_Servicio

        SET @paso = '04_Carga_Dim_Diagnostico_Servicio';
        SET @tabla = 'dw.Dim_Diagnostico_Servicio';

        ;WITH DiagRaw AS (
            SELECT DISTINCT
                'SIS' AS fuente_datos,
                COALESCE(NULLIF(LTRIM(RTRIM(cod_servicio)), ''), 'No especificado') AS codigo,
                COALESCE(NULLIF(LTRIM(RTRIM(desc_servicio)), ''), 'No especificado') AS descripcion,
                COALESCE(NULLIF(LTRIM(RTRIM(plan_seguro)), ''), 'No especificado') AS categoria_detalle
            FROM dbo.atenciones_sis_la_libertad

            UNION

            SELECT DISTINCT
                'DENGUE' AS fuente_datos,
                COALESCE(NULLIF(LTRIM(RTRIM(diagnostic)), ''), 'No especificado') AS codigo,
                COALESCE(NULLIF(LTRIM(RTRIM(enfermedad)), ''), 'No especificado') AS descripcion,
                COALESCE(NULLIF(LTRIM(RTRIM(tipo_dx)), ''), 'No especificado') AS categoria_detalle
            FROM dbo.T_Dengue
        )
        INSERT INTO dw.Dim_Diagnostico_Servicio (fuente_datos, codigo, descripcion, categoria_detalle)
        SELECT fuente_datos, codigo, descripcion, categoria_detalle
        FROM DiagRaw;

        SET @filas = @@ROWCOUNT;
        INSERT INTO dw.etl_log_ejecucion (fecha_fin, paso_etl, tabla_destino, registros_insertados, estado, mensaje)
        VALUES (SYSDATETIME(), @paso, @tabla, @filas, 'OK', 'Dimensión diagnóstico/servicio cargada para SIS y Dengue.');

        -- Cargar dw.Fact_Atenciones_SIS

        SET @paso = '05_Carga_Fact_Atenciones_SIS';
        SET @tabla = 'dw.Fact_Atenciones_SIS';

        INSERT INTO dw.Fact_Atenciones_SIS (
            sk_tiempo, sk_geografia, sk_paciente, sk_diag_serv,
            cod_ipress, ipress, nivel_eess, total_atenciones
        )
        SELECT
            dt.sk_tiempo,
            dg.sk_geografia,
            dp.sk_paciente,
            dds.sk_diag_serv,
            COALESCE(NULLIF(LTRIM(RTRIM(s.cod_ipress)), ''), 'No especificado'),
            COALESCE(NULLIF(LTRIM(RTRIM(s.ipress)), ''), 'No especificado'),
            COALESCE(NULLIF(LTRIM(RTRIM(s.nivel_eess)), ''), 'No especificado'),
            ISNULL(s.atenciones, 0)
        FROM dbo.atenciones_sis_la_libertad s
        INNER JOIN dw.Dim_Tiempo dt
            ON dt.anio = ISNULL(s.anio, 0)
           AND dt.mes = CASE WHEN ISNULL(s.mes, 0) BETWEEN 1 AND 12 THEN s.mes ELSE 0 END
           AND dt.semana_epidem = 0
        INNER JOIN dw.Dim_Geografia dg
            ON dg.departamento = COALESCE(NULLIF(LTRIM(RTRIM(s.region)), ''), 'No especificado')
           AND dg.provincia = COALESCE(NULLIF(LTRIM(RTRIM(s.provincia)), ''), 'No especificado')
           AND dg.distrito = COALESCE(NULLIF(LTRIM(RTRIM(s.distrito)), ''), 'No especificado')
           AND dg.ubigeo = COALESCE(NULLIF(LTRIM(RTRIM(s.ubigeo_distrito)), ''), 'No especificado')
        INNER JOIN dw.Dim_Paciente dp
            ON dp.sexo = COALESCE(NULLIF(LTRIM(RTRIM(s.sexo)), ''), 'No especificado')
           AND dp.grupo_etario_homologado = COALESCE(NULLIF(LTRIM(RTRIM(s.grupo_edad)), ''), 'No especificado')
           AND dp.detalle_origen = 'SIS grupo_edad'
        INNER JOIN dw.Dim_Diagnostico_Servicio dds
            ON dds.fuente_datos = 'SIS'
           AND dds.codigo = COALESCE(NULLIF(LTRIM(RTRIM(s.cod_servicio)), ''), 'No especificado')
           AND dds.descripcion = COALESCE(NULLIF(LTRIM(RTRIM(s.desc_servicio)), ''), 'No especificado')
           AND dds.categoria_detalle = COALESCE(NULLIF(LTRIM(RTRIM(s.plan_seguro)), ''), 'No especificado');

        SET @filas = @@ROWCOUNT;
        INSERT INTO dw.etl_log_ejecucion (fecha_fin, paso_etl, tabla_destino, registros_insertados, estado, mensaje)
        VALUES (SYSDATETIME(), @paso, @tabla, @filas, 'OK', 'Hechos de atenciones SIS cargados en el modelo dimensional.');

        -- Cargar dw.Fact_Casos_Dengue

        SET @paso = '06_Carga_Fact_Casos_Dengue';
        SET @tabla = 'dw.Fact_Casos_Dengue';

        INSERT INTO dw.Fact_Casos_Dengue (
            sk_tiempo, sk_geografia, sk_paciente, sk_diag_serv,
            localidad, localcod, total_casos
        )
        SELECT
            dt.sk_tiempo,
            dg.sk_geografia,
            dp.sk_paciente,
            dds.sk_diag_serv,
            COALESCE(NULLIF(LTRIM(RTRIM(d.localidad)), ''), 'No especificado'),
            COALESCE(NULLIF(LTRIM(RTRIM(d.localcod)), ''), 'No especificado'),
            1
        FROM dbo.T_Dengue d
        INNER JOIN dw.Dim_Tiempo dt
            ON dt.anio = ISNULL(d.ano, 0)
           AND dt.semana_epidem = ISNULL(d.semana, 0)
        INNER JOIN dw.Dim_Geografia dg
            ON dg.departamento = COALESCE(NULLIF(LTRIM(RTRIM(d.departamento)), ''), 'No especificado')
           AND dg.provincia = COALESCE(NULLIF(LTRIM(RTRIM(d.provincia)), ''), 'No especificado')
           AND dg.distrito = COALESCE(NULLIF(LTRIM(RTRIM(d.distrito)), ''), 'No especificado')
           AND dg.ubigeo = COALESCE(NULLIF(LTRIM(RTRIM(d.ubigeo)), ''), 'No especificado')
        INNER JOIN dw.Dim_Paciente dp
            ON dp.sexo = COALESCE(NULLIF(LTRIM(RTRIM(d.sexo)), ''), 'No especificado')
           AND dp.detalle_origen = CONCAT('Dengue ', COALESCE(NULLIF(d.tipo_edad, ''), 'N/A'), ':', CAST(ISNULL(d.edad, -1) AS VARCHAR(10)))
        INNER JOIN dw.Dim_Diagnostico_Servicio dds
            ON dds.fuente_datos = 'DENGUE'
           AND dds.codigo = COALESCE(NULLIF(LTRIM(RTRIM(d.diagnostic)), ''), 'No especificado')
           AND dds.descripcion = COALESCE(NULLIF(LTRIM(RTRIM(d.enfermedad)), ''), 'No especificado')
           AND dds.categoria_detalle = COALESCE(NULLIF(LTRIM(RTRIM(d.tipo_dx)), ''), 'No especificado');

        SET @filas = @@ROWCOUNT;
        INSERT INTO dw.etl_log_ejecucion (fecha_fin, paso_etl, tabla_destino, registros_insertados, estado, mensaje)
        VALUES (SYSDATETIME(), @paso, @tabla, @filas, 'OK', 'Hechos de vigilancia de dengue cargados en el modelo dimensional.');

    END TRY
    BEGIN CATCH
        SET @msg = ERROR_MESSAGE();
        INSERT INTO dw.etl_log_ejecucion (fecha_fin, paso_etl, tabla_destino, registros_insertados, estado, mensaje)
        VALUES (SYSDATETIME(), ISNULL(@paso, 'Desconocido'), ISNULL(@tabla, 'N/A'), 0, 'ERROR', LEFT(@msg, 500));
        THROW;
    END CATCH
END;
GO