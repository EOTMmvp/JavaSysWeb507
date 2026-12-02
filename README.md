# JavaSysWeb 507 — Sistema de gestión de inventario

Proyecto semestral de **Lenguajes de Programación II**, Universidad Tecnológica de Panamá.

**Estado:** aplicación probada localmente con Tomcat y SQL Server. Una URL pública de demostración solo se añadirá cuando esté desplegada y validada.

## Tecnologías

- Java 21, Maven, Jakarta Servlets y JSP
- Apache Tomcat 10.1
- Microsoft SQL Server y JDBC
- HTML, CSS y JavaScript; tema morado y dorado

## Módulos de la aplicación

1. Unidades de medida (CRUD)
2. Categorías (CRUD)
3. Productos e inventario (CRUD, existencias y stock mínimo)
4. Métodos de pago
5. Movimientos de inventario (entradas, salidas, historial y reportes)
6. Reposición inteligente (recomendaciones y costo estimado)
7. Mermas y pérdidas (registro, análisis, reportes y CSV)

**Seguridad:** inicio de sesión con contraseñas BCrypt, control de sesiones, roles Administrador/Empleado y cambio de contraseña temporal.

## Estructura

```text
src/main/java/           Modelos, DAO, configuración y controladores
src/main/webapp/         JSP, CSS, JavaScript y recursos web
src/test/                Pruebas de Java
sql/                     Scripts para recrear JavaVentasDB
pom.xml                  Dependencias y configuración Maven
mvnw.cmd / mvnw          Maven Wrapper
```

## Preparación de base de datos

1. Instalar SQL Server y SQL Server Management Studio (SSMS).
2. Ejecutar los scripts preparados en `sql/` según `sql/README.md`.
3. Configurar en Tomcat/IntelliJ las variables `DB_URL`, `DB_USER` y `DB_PASSWORD` siguiendo `.env.example` (NO subir el archivo `.env` real).
4. Crear cuentas de prueba con hashes BCrypt generados para esta instalación; no publicar credenciales reales.

> **Pendiente de completar antes de entregar:** agregar los scripts de esquema, datos de demostración y procedimientos almacenados. El código Java por sí solo no recrea la base SQL Server.

## Compilar y ejecutar

Desde la raíz del repositorio, en Windows:

```powershell
.\mvnw.cmd clean package
```

1. Configurar Tomcat 10.1 y el artefacto WAR en IntelliJ.
2. Establecer las variables de entorno de la conexión en la ejecución de Tomcat.
3. Desplegar el WAR y abrir `/SEMES2_war_exploded/login` en la configuración local de IntelliJ (la ruta puede variar según el despliegue).
4. Verificar login y operaciones de inventario con SQL Server activo.

## Programación orientada a objetos

El código separa modelos, controladores y objetos de acceso a datos (DAO). Antes de la entrega, documentar ejemplos concretos de **herencia, sobrecarga, sobrescritura, abstracción, interfaces, polimorfismo y colecciones** indicando las clases y los métodos donde aparecen.

## Entrega y evidencias

Consultar `docs/CHECKLIST_PROFESOR.md` para preparar la revisión técnica y los materiales del equipo.

## Equipo

Completar los nombres de los integrantes y su contribución real, diferenciando las actividades individuales y grupales.
