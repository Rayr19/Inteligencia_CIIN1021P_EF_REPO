USE DataSaludPeru;
GO

CREATE TABLE dbo.atenciones_sis_la_libertad (
    id_atencion INT IDENTITY(1,1) PRIMARY KEY,
    anio INT NOT NULL,
    mes INT NOT NULL,
    region VARCHAR(100) NOT NULL,
    provincia VARCHAR(100) NOT NULL,
    ubigeo_distrito VARCHAR(20) NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    cod_unidad_ejecutora VARCHAR(30) NOT NULL,
    desc_unidad_ejecutora VARCHAR(150) NOT NULL,
    cod_ipress VARCHAR(30) NOT NULL,
    ipress VARCHAR(150) NOT NULL,
    nivel_eess VARCHAR(50) NOT NULL,
    plan_seguro VARCHAR(100) NOT NULL,
    cod_servicio VARCHAR(30) NOT NULL,
    desc_servicio VARCHAR(150) NOT NULL,
    sexo VARCHAR(20) NOT NULL,
    grupo_edad VARCHAR(50) NOT NULL,
    atenciones INT NOT NULL
);
GO

CREATE TABLE dbo.log_auditoria (
    id_log INT IDENTITY(1,1) PRIMARY KEY,
    fecha_evento DATETIME DEFAULT GETDATE(),
    objeto_origen VARCHAR(100) NOT NULL,
    tipo_operacion VARCHAR(50) NOT NULL,
    tabla_afectada VARCHAR(100) NOT NULL,
    registros_afectados INT NOT NULL,
    detalle VARCHAR(500) NOT NULL
);
GO