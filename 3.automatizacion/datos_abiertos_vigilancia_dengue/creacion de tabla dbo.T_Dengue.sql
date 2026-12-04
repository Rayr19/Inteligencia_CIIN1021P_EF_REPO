CREATE TABLE dbo.T_Dengue (
    id_dengue INT IDENTITY(1,1) PRIMARY KEY,
    departamento VARCHAR(100),
    provincia VARCHAR(100),
    distrito VARCHAR(100),
    localidad VARCHAR(150),
    enfermedad VARCHAR(150),
    ano INT,
    semana INT,
    diagnostic VARCHAR(50),
    tipo_dx VARCHAR(50),
    diresa VARCHAR(50),
    ubigeo VARCHAR(20),
    localcod VARCHAR(50),
    edad INT,
    tipo_edad VARCHAR(20),
    sexo VARCHAR(10)
);
GO