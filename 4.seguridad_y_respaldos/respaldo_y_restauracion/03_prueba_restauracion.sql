RESTORE DATABASE [DataSaludPeru_TestRestore]
FROM DISK = N'C:\BIG DATA\DataSaludPeru_FULL.bak'
WITH
    MOVE N'DataSaludPeru_nuevo' TO N'C:\BIG DATA\DataSaludPeru_TestRestore.mdf',
    MOVE N'DataSaludPeru_nuevo_log' TO N'C:\BIG DATA\DataSaludPeru_TestRestore_log.ldf',
    NORECOVERY,
    REPLACE,
    STATS = 10;
GO

RESTORE DATABASE [DataSaludPeru_TestRestore]
FROM DISK = N'C:\BIG DATA\DataSaludPeru_DIFF.bak'
WITH
    RECOVERY,
    STATS = 10;
GO