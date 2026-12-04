CREATE OR ALTER TRIGGER dbo.trg_validar_dengue
ON dbo.T_Dengue
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE (edad IS NOT NULL AND edad < 0)
           OR (semana IS NOT NULL AND (semana < 1 OR semana > 53))
    )
    BEGIN
        RAISERROR('[ERROR EN TRIGGER]: Valor invalido en edad o semana en T_Dengue.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;
END;
GO