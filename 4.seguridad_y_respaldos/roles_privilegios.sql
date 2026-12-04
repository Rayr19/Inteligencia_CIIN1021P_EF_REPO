USE DataSaludPeru;
GO

CREATE ROLE rol_analista_salud;
CREATE ROLE rol_operador_registro;
CREATE ROLE rol_admin_datos;
GO

GRANT SELECT ON dbo.atenciones_sis_la_libertad TO rol_analista_salud;
GRANT SELECT ON dbo.T_Dengue TO rol_analista_salud;
GRANT EXECUTE ON dbo.sp_consultar_atenciones_por_provincia TO rol_analista_salud;
GRANT EXECUTE ON dbo.sp_consultar_dengue TO rol_analista_salud;
GRANT EXECUTE ON dbo.fn_total_atenciones_periodo TO rol_analista_salud;
GRANT EXECUTE ON dbo.fn_total_casos_dengue_semana TO rol_analista_salud;
DENY SELECT, INSERT, UPDATE, DELETE ON dbo.log_auditoria TO rol_analista_salud;

GRANT SELECT ON dbo.atenciones_sis_la_libertad TO rol_operador_registro;
GRANT SELECT ON dbo.T_Dengue TO rol_operador_registro;
GRANT EXECUTE ON dbo.sp_registrar_atencion_sis TO rol_operador_registro;
GRANT EXECUTE ON dbo.sp_registrar_dengue TO rol_operador_registro;
GRANT EXECUTE ON dbo.sp_consultar_atenciones_por_provincia TO rol_operador_registro;
GRANT EXECUTE ON dbo.sp_consultar_dengue TO rol_operador_registro;
GRANT EXECUTE ON dbo.fn_total_atenciones_periodo TO rol_operador_registro;
GRANT EXECUTE ON dbo.fn_total_casos_dengue_semana TO rol_operador_registro;
DENY SELECT, UPDATE, DELETE ON dbo.log_auditoria TO rol_operador_registro;

GRANT SELECT, INSERT, UPDATE ON [dbo].[atenciones_sis_la_libertad] TO [rol_admin_datos];
GRANT SELECT, INSERT, UPDATE ON [dbo].[T_Dengue] TO [rol_admin_datos];
GRANT SELECT ON [dbo].[log_auditoria] TO [rol_admin_datos];
GRANT EXECUTE ON [dbo].[sp_registrar_atencion_sis] TO [rol_admin_datos];
GRANT EXECUTE ON [dbo].[sp_registrar_dengue] TO [rol_admin_datos];
GRANT EXECUTE ON [dbo].[sp_consultar_atenciones_por_provincia] TO [rol_admin_datos];
GRANT EXECUTE ON [dbo].[sp_consultar_dengue] TO [rol_admin_datos];
GRANT EXECUTE ON [dbo].[fn_total_atenciones_periodo] TO [rol_admin_datos];
GRANT EXECUTE ON [dbo].[fn_total_casos_dengue_semana] TO [rol_admin_datos];
DENY DELETE, ALTER ON [dbo].[log_auditoria] TO [rol_admin_datos];
GO