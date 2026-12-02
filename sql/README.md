# Scripts para recrear JavaVentasDB

La guía exige scripts SQL de creación de base, tablas, datos de prueba y procedimientos almacenados. **Aún deben exportarse desde el SSMS del equipo:** esta carpeta contiene instrucciones, no una copia real de la base.

## Exportación desde SQL Server Management Studio

1. Conectarse a SQL Server y expandir **Bases de datos > JavaVentasDB**.
2. Clic derecho sobre `JavaVentasDB` > **Tareas > Generar scripts**.
3. Elegir **Crear scripts para todos los objetos de la base de datos** (o seleccionar explícitamente las tablas y procedimientos utilizados).
4. En **Establecer opciones de scripting > Avanzadas**, elegir **Tipos de datos que se deben incluir en el script = Esquema y datos**. Activar claves primarias, foráneas, índices y restricciones pertinentes.
5. Guardar el `.sql` y revisar que incluya la definición y el orden de creación de tablas, relaciones y procedimientos almacenados.
6. **No publicar** usuarios reales, contraseñas, claves de conexión, datos de clientes, hashes de cuentas reales, configuraciones personales del servidor ni permisos atados a un usuario local específico.
7. Sustituir por datos ficticios. Generar las credenciales de demostración para el nuevo entorno con BCrypt; incluir instrucciones para hacerlo, no contraseñas privadas.
8. Probar el script en una **base de datos de pruebas separada** para verificar que realmente reconstruye el sistema sin alterar la base original.

## Objetos esperados

Tablas base de la guía: `Rol`, `Usuario`, `UnidadMedida`, `Categoria` y `Producto`.

Tablas adicionales empleadas en el proyecto: `MetodoPago` y `MovimientoInventario` (comprobar nombre real de tablas en SSMS).

Módulos como Reposición y Mermas pueden basarse en vistas/procedimientos sobre esas tablas sin crear una nueva tabla.

Incluye todos los procedimientos almacenados que invoquen los DAO Java; ejemplos: `sp_loginUsuario`, `sp_cambiarClave`, `sp_Producto_Guardar`, `sp_MovimientoInventario_Registrar`, `sp_Producto_Reposicion`, `sp_Merma_Registrar`, `sp_Merma_Reporte` (verifica sus nombres exactos contra SSMS).

No subir copias `.bak`, `.mdf` o `.ldf` al repositorio.
