BACKUP DATABASE [DataSaludPeru]
TO DISK = N'C:\BIG DATA\DataSaludPeru_FULL.bak'
WITH
    INIT,
    COMPRESSION,
    STATS = 10,
    NAME = N'DataSaludPeru-Full Database Backup';
GO