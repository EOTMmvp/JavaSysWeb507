-- =====================================================================
-- JAVASYSWEB 507 | 02_datos_demo.sql
-- Datos FICTICIOS para una instalacion local de demostracion.
-- Ejecutar DESPUES de 00_crear_base_datos.sql y
-- 01_estructura_y_procedimientos.sql, sobre una INSTALACION NUEVA.
-- No ejecutar sobre una base de produccion o con datos importantes.
--
-- Las cuentas de ejemplo tienen contrasenas PUBLICAS para demostracion
-- local. Ambas requieren cambio obligatorio al primer inicio de sesion.
-- NO conservar estas credenciales si se publica la aplicacion en internet.
-- =====================================================================

USE [JavaVentasDB];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF OBJECT_ID(N'dbo.Rol', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Usuario', N'U') IS NULL
   OR OBJECT_ID(N'dbo.UnidadMedida', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Categoria', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Producto', N'U') IS NULL
   OR OBJECT_ID(N'dbo.MetodoPago', N'U') IS NULL
   OR OBJECT_ID(N'dbo.MovimientoInventario', N'U') IS NULL
BEGIN
    RAISERROR(N'Faltan tablas: primero ejecuta 01_estructura_y_procedimientos.sql.', 16, 1);
    RETURN;
END;

BEGIN TRY
BEGIN TRANSACTION;

    -- 1. Roles
    IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE NombreRol = N'Administrador')
        INSERT INTO dbo.Rol (NombreRol, Activo) VALUES (N'Administrador', 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE NombreRol = N'Empleado')
        INSERT INTO dbo.Rol (NombreRol, Activo) VALUES (N'Empleado', 1);

    -- 2. Unidades de medida
    IF NOT EXISTS (SELECT 1 FROM dbo.UnidadMedida WHERE NombreUnidad = N'Unidad')
        INSERT INTO dbo.UnidadMedida (NombreUnidad, Abreviatura, Activo)
        VALUES (N'Unidad', N'und', 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.UnidadMedida WHERE NombreUnidad = N'Kilogramo')
        INSERT INTO dbo.UnidadMedida (NombreUnidad, Abreviatura, Activo)
        VALUES (N'Kilogramo', N'kg', 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.UnidadMedida WHERE NombreUnidad = N'Litro')
        INSERT INTO dbo.UnidadMedida (NombreUnidad, Abreviatura, Activo)
        VALUES (N'Litro', N'L', 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.UnidadMedida WHERE NombreUnidad = N'Gramo')
        INSERT INTO dbo.UnidadMedida (NombreUnidad, Abreviatura, Activo)
        VALUES (N'Gramo', N'g', 1);

    -- 3. Categorias: obtener las llaves de la tabla, no asumir IDs fijos.
    DECLARE @Unidad INT = (SELECT TOP (1) IdUnidadMedida
                            FROM dbo.UnidadMedida WHERE NombreUnidad = N'Unidad');
    DECLARE @Litro INT = (SELECT TOP (1) IdUnidadMedida
                           FROM dbo.UnidadMedida WHERE NombreUnidad = N'Litro');

    IF NOT EXISTS (SELECT 1 FROM dbo.Categoria WHERE NombreCategoria = N'Bebidas')
        INSERT INTO dbo.Categoria (IdUnidadMedida, NombreCategoria, Descripcion, Activo)
        VALUES (@Litro, N'Bebidas', N'Bebidas y productos liquidos de demostracion', 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.Categoria WHERE NombreCategoria = N'Alimentos')
        INSERT INTO dbo.Categoria (IdUnidadMedida, NombreCategoria, Descripcion, Activo)
        VALUES (@Unidad, N'Alimentos', N'Productos alimenticios de demostracion', 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.Categoria WHERE NombreCategoria = N'Limpieza')
        INSERT INTO dbo.Categoria (IdUnidadMedida, NombreCategoria, Descripcion, Activo)
        VALUES (@Unidad, N'Limpieza', N'Productos de limpieza de demostracion', 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.Categoria WHERE NombreCategoria = N'Papeleria')
        INSERT INTO dbo.Categoria (IdUnidadMedida, NombreCategoria, Descripcion, Activo)
        VALUES (@Unidad, N'Papeleria', N'Articulos escolares de demostracion', 1);

    -- 4. Metodos de pago
    IF NOT EXISTS (SELECT 1 FROM dbo.MetodoPago WHERE NombreMetodo = N'Efectivo')
        INSERT INTO dbo.MetodoPago (NombreMetodo, Descripcion, Activo)
        VALUES (N'Efectivo', N'Pago en efectivo', 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.MetodoPago WHERE NombreMetodo = N'Tarjeta')
        INSERT INTO dbo.MetodoPago (NombreMetodo, Descripcion, Activo)
        VALUES (N'Tarjeta', N'Pago con tarjeta de debito o credito', 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.MetodoPago WHERE NombreMetodo = N'Yappy')
        INSERT INTO dbo.MetodoPago (NombreMetodo, Descripcion, Activo)
        VALUES (N'Yappy', N'Pago digital por Yappy', 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.MetodoPago WHERE NombreMetodo = N'Transferencia')
        INSERT INTO dbo.MetodoPago (NombreMetodo, Descripcion, Activo)
        VALUES (N'Transferencia', N'Transferencia bancaria', 1);

    -- 5. Productos ficticios: uno normal, uno bajo y uno agotado.
    DECLARE @Bebidas INT = (SELECT TOP (1) IdCategoria FROM dbo.Categoria
                            WHERE NombreCategoria = N'Bebidas');
    DECLARE @Alimentos INT = (SELECT TOP (1) IdCategoria FROM dbo.Categoria
                              WHERE NombreCategoria = N'Alimentos');
    DECLARE @Limpieza INT = (SELECT TOP (1) IdCategoria FROM dbo.Categoria
                             WHERE NombreCategoria = N'Limpieza');
    DECLARE @Papeleria INT = (SELECT TOP (1) IdCategoria FROM dbo.Categoria
                              WHERE NombreCategoria = N'Papeleria');

    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = N'DM507-BEB-01')
        INSERT INTO dbo.Producto
            (IdCategoria, Codigo, Descripcion, PrecioCompra, PrecioVenta,
             Cantidad, Activo, StockMinimo)
        VALUES (@Bebidas, N'DM507-BEB-01', N'Agua de demostracion 1 litro',
                0.65, 1.30, 30.000, 1, 15.000);

    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = N'DM507-ALI-01')
        INSERT INTO dbo.Producto
            (IdCategoria, Codigo, Descripcion, PrecioCompra, PrecioVenta,
             Cantidad, Activo, StockMinimo)
        VALUES (@Alimentos, N'DM507-ALI-01', N'Galletas de demostracion',
                1.10, 2.00, 4.000, 1, 12.000);

    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = N'DM507-LIM-01')
        INSERT INTO dbo.Producto
            (IdCategoria, Codigo, Descripcion, PrecioCompra, PrecioVenta,
             Cantidad, Activo, StockMinimo)
        VALUES (@Limpieza, N'DM507-LIM-01', N'Jabon de demostracion',
                1.75, 3.50, 0.000, 1, 8.000);

    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = N'DM507-PAP-01')
        INSERT INTO dbo.Producto
            (IdCategoria, Codigo, Descripcion, PrecioCompra, PrecioVenta,
             Cantidad, Activo, StockMinimo)
        VALUES (@Papeleria, N'DM507-PAP-01', N'Cuaderno de demostracion',
                1.00, 1.90, 25.000, 1, 6.000);

    -- 6. Usuarios SOLO para demostracion local.
    -- Hashes BCrypt $2a$ de factor 12 compatibles con jBCrypt.
    -- admin_demo:    Admin507!SoloDemo
    -- empleado_demo: Empleado507!Demo
    -- ResetearClave=1 obliga a cambiar cada clave al primer acceso.
    DECLARE @RolAdmin INT = (SELECT TOP (1) IdRol FROM dbo.Rol
                             WHERE NombreRol = N'Administrador');
    DECLARE @RolEmpleado INT = (SELECT TOP (1) IdRol FROM dbo.Rol
                                WHERE NombreRol = N'Empleado');

    IF NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE NombreUsuario = N'admin_demo')
        INSERT INTO dbo.Usuario
            (IdRol, NombreCompleto, NombreUsuario, Clave, ResetearClave, Activo)
        VALUES
            (@RolAdmin, N'Administrador de demostracion', N'admin_demo',
             '$2a$12$2ISzfaUrxCV6ZGOzMFyyKuPa755jj6xvMIYo6L1e4mDKLZ/dR5dFi', 1, 1);

    IF NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE NombreUsuario = N'empleado_demo')
        INSERT INTO dbo.Usuario
            (IdRol, NombreCompleto, NombreUsuario, Clave, ResetearClave, Activo)
        VALUES
            (@RolEmpleado, N'Empleado de demostracion', N'empleado_demo',
             '$2a$12$E9n8MqPPyEpGI5I.RhwCQu/wBnpqBnQUK31kOLuB7s3cnIRSBqhhG', 1, 1);

    -- No se insertan movimientos inventados: se crean desde la aplicacion.
COMMIT TRANSACTION;
PRINT N'Datos de demostracion cargados correctamente.';

END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    DECLARE @Mensaje NVARCHAR(4000) = ERROR_MESSAGE();
    RAISERROR(@Mensaje, 16, 1);
END CATCH;
GO

-- Resumen sin revelar hashes ni contrasenas almacenadas.
SELECT N'Rol' AS Tabla, COUNT(*) AS Registros FROM dbo.Rol
UNION ALL SELECT N'Usuario', COUNT(*) FROM dbo.Usuario
UNION ALL SELECT N'UnidadMedida', COUNT(*) FROM dbo.UnidadMedida
UNION ALL SELECT N'Categoria', COUNT(*) FROM dbo.Categoria
UNION ALL SELECT N'Producto', COUNT(*) FROM dbo.Producto
UNION ALL SELECT N'MetodoPago', COUNT(*) FROM dbo.MetodoPago
UNION ALL SELECT N'MovimientoInventario', COUNT(*) FROM dbo.MovimientoInventario;
GO
