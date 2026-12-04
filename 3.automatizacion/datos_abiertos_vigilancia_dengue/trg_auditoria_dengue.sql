CREATE OR ALTER TRIGGER dbo.trg_auditoria_dengue
ON dbo.T_Dengue
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @TipoOperacion VARCHAR(50);
    DECLARE @FilasAfectadas INT = 0;

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        SET @TipoOperacion = 'UPDATE';
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        SET @TipoOperacion = 'INSERT';
    ELSE IF EXISTS (SELECT 1 FROM deleted)
        SET @TipoOperacion = 'DELETE';
    ELSE
        RETURN;

    IF @TipoOperacion = 'DELETE'
        SELECT @FilasAfectadas = COUNT(*) FROM deleted;
    ELSE
        SELECT @FilasAfectadas = COUNT(*) FROM inserted;

    INSERT INTO dbo.log_auditoria (
        objeto_origen,
        tipo_operacion,
        tabla_afectada,
        registros_afectados,
        detalle
    )
    VALUES (
        'trg_auditoria_dengue',
        @TipoOperacion,
        'T_Dengue',
        @FilasAfectadas,
        'Operacion ' + @TipoOperacion + ' ejecutada en T_Dengue.'
    );
END;
GO