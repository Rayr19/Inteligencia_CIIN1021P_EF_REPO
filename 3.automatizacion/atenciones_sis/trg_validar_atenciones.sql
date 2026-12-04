CREATE OR ALTER TRIGGER dbo.trg_validar_atenciones
ON dbo.atenciones_sis_la_libertad
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE atenciones < 0
           OR mes < 1
           OR mes > 12
    )
    BEGIN
        RAISERROR('[ERROR EN TRIGGER]: Valor invalido en atenciones o mes.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;
END;
GO