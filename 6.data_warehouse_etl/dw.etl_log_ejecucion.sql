IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'dw')
BEGIN
    EXEC('CREATE SCHEMA dw');
END
GO

CREATE TABLE dw.etl_log_ejecucion (
    id_etl_log INT IDENTITY(1,1) PRIMARY KEY,
    fecha_inicio DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    fecha_fin DATETIME2 NULL,
    paso_etl VARCHAR(100) NOT NULL,
    tabla_destino VARCHAR(100) NOT NULL,
    registros_insertados INT NOT NULL DEFAULT 0,
    estado VARCHAR(20) NOT NULL,
    mensaje VARCHAR(500) NULL
);
GO