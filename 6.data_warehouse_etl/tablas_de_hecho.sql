CREATE TABLE dw.Fact_Atenciones_SIS (
    id_fact_sis BIGINT IDENTITY(1,1) PRIMARY KEY,
    sk_tiempo INT NOT NULL FOREIGN KEY REFERENCES dw.Dim_Tiempo(sk_tiempo),
    sk_geografia INT NOT NULL FOREIGN KEY REFERENCES dw.Dim_Geografia(sk_geografia),
    sk_paciente INT NOT NULL FOREIGN KEY REFERENCES dw.Dim_Paciente(sk_paciente),
    sk_diag_serv INT NOT NULL FOREIGN KEY REFERENCES dw.Dim_Diagnostico_Servicio(sk_diag_serv),
    cod_ipress VARCHAR(30) NOT NULL,
    ipress VARCHAR(150) NOT NULL,
    nivel_eess VARCHAR(50) NOT NULL,
    total_atenciones INT NOT NULL
);
GO

CREATE TABLE dw.Fact_Casos_Dengue (
    id_fact_dengue BIGINT IDENTITY(1,1) PRIMARY KEY,
    sk_tiempo INT NOT NULL FOREIGN KEY REFERENCES dw.Dim_Tiempo(sk_tiempo),
    sk_geografia INT NOT NULL FOREIGN KEY REFERENCES dw.Dim_Geografia(sk_geografia),
    sk_paciente INT NOT NULL FOREIGN KEY REFERENCES dw.Dim_Paciente(sk_paciente),
    sk_diag_serv INT NOT NULL FOREIGN KEY REFERENCES dw.Dim_Diagnostico_Servicio(sk_diag_serv),
    localidad VARCHAR(150) NOT NULL,
    localcod VARCHAR(50) NOT NULL,
    total_casos INT NOT NULL DEFAULT 1
);
GO