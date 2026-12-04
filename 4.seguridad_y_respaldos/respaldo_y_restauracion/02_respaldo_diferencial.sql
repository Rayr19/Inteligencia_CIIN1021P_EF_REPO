BACKUP DATABASE [DataSaludPeru]
TO DISK = N'C:\BIG DATA\DataSaludPeru_DIFF.bak'
WITH
    DIFFERENTIAL,
    INIT,
    COMPRESSION,
    STATS = 10,
    NAME = N'DataSaludPeru-Differential Backup';
GO