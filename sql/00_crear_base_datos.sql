
-- =============================================
-- JAVASYSWEB 507
-- CREACIÓN DE LA BASE DE DATOS
-- =============================================

USE master;
GO

IF DB_ID(N'JavaVentasDB') IS NULL
BEGIN
EXEC(N'CREATE DATABASE [JavaVentasDB]');
    PRINT 'Base de datos JavaVentasDB creada.';
END
ELSE
BEGIN
    PRINT 'JavaVentasDB ya existe.';
END;
GO

USE JavaVentasDB;
GO

PRINT 'Base de datos lista para instalar el sistema.';
GO
