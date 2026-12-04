CREATE OR ALTER TRIGGER dbo.trg_auditoria_atenciones
ON dbo.atenciones_sis_la_libertad
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @operacion VARCHAR(20);
    DECLARE @cantidad INT = 0;
    DECLARE @usuario VARCHAR(128) = SUSER_SNAME();
    DECLARE @rol VARCHAR(128) = USER_NAME();

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        SET @operacion = 'UPDATE';
        SELECT @cantidad = COUNT(*) FROM inserted;
    END
    ELSE IF EXISTS (SELECT 1 FROM inserted)
    BEGIN
        SET @operacion = 'INSERT';
        SELECT @cantidad = COUNT(*) FROM inserted;
    END
    ELSE IF EXISTS (SELECT 1 FROM deleted)
    BEGIN
        SET @operacion = 'DELETE';
        SELECT @cantidad = COUNT(*) FROM deleted;
    END
    ELSE
    BEGIN
        RETURN;
    END;

    INSERT INTO dbo.log_auditoria (
        fecha_evento,
        objeto_origen,
        tipo_operacion,
        tabla_afectada,
        registros_afectados,
        detalle
    )
    VALUES (
        GETDATE(),
        'trg_auditoria_atenciones',
        @operacion,
        'atenciones_sis_la_libertad',
        @cantidad,
        'Operacion ' + @operacion + ' | Usuario: ' + @usuario + ' | Rol: ' + @rol
    );
END;
GO