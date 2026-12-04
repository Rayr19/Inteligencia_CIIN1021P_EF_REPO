CREATE TABLE dw.Dim_Tiempo (
    sk_tiempo INT IDENTITY(1,1) PRIMARY KEY,
    anio INT NOT NULL,
    mes INT NOT NULL,             
    trimestre INT NOT NULL,       
    semana_epidem INT NOT NULL,   
    periodo_etiqueta VARCHAR(20) NOT NULL 
);
GO


CREATE TABLE dw.Dim_Geografia (
    sk_geografia INT IDENTITY(1,1) PRIMARY KEY,
    departamento VARCHAR(100) NOT NULL,
    provincia VARCHAR(100) NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    ubigeo VARCHAR(20) NOT NULL,
    ambito_focalizado VARCHAR(30) NOT NULL 
);
GO


CREATE TABLE dw.Dim_Paciente (
    sk_paciente INT IDENTITY(1,1) PRIMARY KEY,
    sexo VARCHAR(20) NOT NULL,
    grupo_etario_homologado VARCHAR(50) NOT NULL, 
    detalle_origen VARCHAR(50) NOT NULL
);
GO

CREATE TABLE dw.Dim_Diagnostico_Servicio (
    sk_diag_serv INT IDENTITY(1,1) PRIMARY KEY,
    fuente_datos VARCHAR(20) NOT NULL,
    codigo VARCHAR(50) NOT NULL,       
    descripcion VARCHAR(150) NOT NULL, 
    categoria_detalle VARCHAR(100) NOT NULL 
);
GO