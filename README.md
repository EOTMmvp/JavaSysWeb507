# JavaSysWeb 507 🛒

**Sistema web de gestión de inventario** · *La mejor tienda de Panamá 507*

Proyecto académico desarrollado con Java, Jakarta Servlets, JSP y Microsoft SQL Server. Cuenta con una interfaz adaptable con colores morado y dorado.

> **Estado:** versión académica de demostración. La instalación local de la base de datos se comprobó con siete tablas, veintisiete procedimientos almacenados y registros ficticios. También se probó el inicio de sesión de los dos roles y la consulta de productos y movimientos desde Tomcat. Antes de una publicación en Internet hacen falta verificaciones de seguridad y una infraestructura de alojamiento.

## Funciones

- Inicio y cierre de sesión; contraseñas almacenadas mediante BCrypt y cambio obligatorio en el primer acceso para cuentas de prueba.
- Roles de **Administrador** y **Empleado**; el segundo está orientado a consultas. Deben verificarse todas las restricciones también en el servidor.
- Gestión de unidades de medida, categorías, productos y métodos de pago.
- Control de existencias con entradas y salidas; historial, filtros y exportación CSV.
- **Reposición inteligente:** alerta de stock bajo y agotado, cantidad recomendada de reposición y costo de compra estimado.
- **Mermas y pérdidas:** registro de causas y disminución del inventario, historial filtrable, estimación económica y visualizaciones.
- Panel general con métricas del inventario.

  
## 🌐 Demostración en línea

JavaSysWeb 507 es un sistema web de gestión de inventario
desarrollado con Java 21, JSP, Servlets, Tomcat y SQL Server.

### Acceder a la aplicación

https://chapter-sandpaper-canned.ngrok-free.dev/SEMES2_war_exploded/login

La demostración utiliza ngrok con autenticación adicional.

- Usuario de acceso externo: equipo507
- Contraseña: solicitarla al responsable del proyecto.
- Cuentas de prueba de la aplicación: admin_demo y empleado_demo.

La aplicación utiliza la base de datos JavaVentasDB_Prueba
con información ficticia.

### Disponibilidad

Esta es una demostración académica alojada temporalmente
en una computadora local.

El enlace funciona únicamente cuando Tomcat, SQL Server
y ngrok están ejecutándose.

### Instalación local

Los scripts SQL están en la carpeta `sql/`:

1. `00_crear_base_datos.sql`
2. `01_estructura_y_procedimientos.sql`
3. `02_datos_demo.sql`

Consultar las instrucciones de instalación del repositorio.


## Tecnologías y requisitos

| Componente | Requisito de referencia |
|---|---|
| Lenguaje | Java 21 |
| Compilación | Apache Maven (incluye Maven Wrapper `mvnw.cmd`) |
| Aplicación web | Jakarta Servlet + JSP |
| Servidor | Apache Tomcat 10.1.x |
| Base de datos | Microsoft SQL Server (probado localmente con SQL Server 2022 Express) |
| Administración de BD | SQL Server Management Studio (SSMS) |
| Desarrollo | IntelliJ IDEA, u otro IDE compatible con Maven |

> **Importante:** GitHub almacena el código, pero no ejecuta la aplicación ni aloja automáticamente SQL Server. Esta aplicación no es un proyecto estático y no se puede desplegar directamente en Vercel como un sitio HTML.

## Instalación local

### 1. Descargar el proyecto

```powershell
git clone https://github.com/EOTMmvp/JavaSysWeb507.git
cd JavaSysWeb507
```

Si el repositorio es privado, se necesita acceso autorizado.

### 2. Preparar SQL Server

Abrir SSMS con una cuenta que tenga permiso para crear bases de datos y objetos. Ejecutar, **en este orden**, el contenido de:

1. `sql/00_crear_base_datos.sql`: crea `JavaVentasDB` si no existe.
2. `sql/01_estructura_y_procedimientos.sql`: instala tablas, claves, relaciones y procedimientos. **Ejecutar únicamente sobre una base nueva sin esas tablas**.
3. `sql/02_datos_demo.sql`: agrega datos de demostración a una instalación nueva; no ejecutar sobre bases con datos importantes.

La instalación de prueba creó correctamente las siete tablas `Rol`, `Usuario`, `UnidadMedida`, `Categoria`, `Producto`, `MetodoPago` y `MovimientoInventario`, junto con 27 procedimientos almacenados. Los registros de prueba incluyen cuatro productos: dos normales, uno bajo de stock y uno agotado.

**Advertencia:** los scripts usan `JavaVentasDB`. No ejecutarlos sobre otra base sin revisar primero y ajustar todas las referencias `USE`.

### 3. Configurar un usuario de conexión SQL Server

Crear o reutilizar una cuenta de autenticación SQL con los permisos **mínimos necesarios** para los procedimientos y consultas de la aplicación. Para la instalación académica se utilizó el nombre `semes22_app`; su contraseña **no** debe estar en el repositorio. Las credenciales se configuran en el servidor, no en archivos públicos.

Con una cuenta administrativa, una vez creado el *login* SQL de la aplicación, se puede establecer el usuario y permiso para invocar procedimientos así:

```sql
USE [JavaVentasDB];
GO
IF USER_ID(N'semes22_app') IS NULL
    CREATE USER [semes22_app] FOR LOGIN [semes22_app];
GO
GRANT EXECUTE ON SCHEMA::dbo TO [semes22_app];
GO
```

Si alguna consulta directa de un DAO necesita permisos de lectura, conceder `SELECT` **únicamente sobre los objetos requeridos**, después de verificar esa necesidad. No usar permisos de administrador para la aplicación.

### 4. Configurar las variables de entorno

En la configuración de ejecución de **Tomcat** (IntelliJ: **Run → Edit Configurations → Tomcat → Startup/Connection → Run → Environment Variables**) definir:

```dotenv
DB_URL=jdbc:sqlserver://localhost:1433;databaseName=JavaVentasDB;encrypt=true;trustServerCertificate=true
DB_USER=semes22_app
DB_PASSWORD=ESTABLECER_LOCALMENTE_UNA_CONTRASENA_SEGURA
```

`trustServerCertificate=true` se ha utilizado para el entorno local de desarrollo; en un despliegue público debe configurarse y validarse un certificado TLS adecuado. No publicar contraseñas reales, archivos `.env` ni configuraciones privadas del IDE.

**Atención:** en IntelliJ, introducir cada variable por separado en la tabla de variables; el valor `DB_URL` incluye puntos y coma.

### 5. Compilar y ejecutar

En Windows, desde la carpeta principal:

```powershell
.\mvnw.cmd clean package
```

Desplegar el archivo WAR generado en `target/` sobre Apache Tomcat 10.1 con Java 21. El nombre exacto del contexto web depende de la configuración de Tomcat.

Durante el desarrollo con IntelliJ, se utilizó:

```text
http://localhost:8080/SEMES2_war_exploded/login
```

Si se despliega el WAR con otro nombre/contexto, ajustar la URL correspondiente.

## Cuentas de demostración

`02_datos_demo.sql` incluye las cuentas **ficticias** `admin_demo` y `empleado_demo`; sus contraseñas iniciales están documentadas dentro de ese script porque son exclusivamente para pruebas locales. Ambas solicitan cambio de contraseña al primer ingreso.

**Nunca dejar estas cuentas ni contraseñas públicas habilitadas en un servidor accesible desde Internet.** Para uso público, desactivar/eliminar las cuentas de demostración y crear usuarios seguros mediante el procedimiento autorizado de administración.

## Comprobaciones realizadas

- `mvn clean package` finalizó con `BUILD SUCCESS`; se ejecutaron seis pruebas automatizadas sin fallas en el entorno de desarrollo (esto no garantiza cobertura completa).
- Se importó el esquema exportado en `JavaVentasDB_Prueba`: **7 tablas y 27 procedimientos**; se verificó la existencia de `sp_Merma_Registrar` y `sp_MovimientoInventario_Registrar`.
- Se cargaron datos de prueba: 2 roles, 2 usuarios, 4 unidades, 4 categorías, 4 productos, 4 métodos de pago y 0 movimientos iniciales.
- Se iniciaron sesiones con `admin_demo` y `empleado_demo` desde Tomcat.
- Como Empleado se visualizaron los cuatro productos con alertas de inventario y el reporte de movimientos vacío esperado.

**Pendiente antes de declarar una validación de seguridad completa:** comprobar los controles de autorización para solicitudes HTTP de escritura enviadas directamente, así como la configuración de sesión, CSRF, y pruebas de extremo a extremo de todos los módulos sobre una instalación limpia.

## Estructura principal

```text
JavaSysWeb507/
├── src/main/java/          # Modelos, DAO, controladores y configuración
├── src/main/webapp/        # JSP, CSS, JavaScript y recursos web
├── src/test/               # Pruebas automatizadas
├── sql/
│   ├── 00_crear_base_datos.sql
│   ├── 01_estructura_y_procedimientos.sql
│   └── 02_datos_demo.sql
├── docs/                   # Documentación complementaria
├── pom.xml
└── README.md
```

## Publicación web

Para un enlace público ejecutable hacen falta:

1. Un servicio que ejecute Java 21 y despliegue una aplicación WAR/Tomcat (o empaquetado compatible).
2. Una instancia de SQL Server accesible de forma segura desde ese servicio, con credenciales gestionadas mediante variables secretas.
3. Configuración de `DB_URL`, `DB_USER` y `DB_PASSWORD` en el alojamiento.
4. Revisión de seguridad: desactivar cuentas demo, usar TLS correcto, restringir tráfico a la base de datos y probar permisos de ambos roles.

Sin esa infraestructura, el enlace de GitHub permite **consultar y descargar el código**, pero no abrir la aplicación en funcionamiento. No es recomendable exponer directamente la base de datos de la computadora personal a Internet.

## Proyecto académico

JavaSysWeb 507 se desarrolló como proyecto de **Lenguajes de Programación II**, con funcionalidades de inventario y ampliaciones de reposición, control de mermas, reportes y presentación visual. El repositorio documenta el trabajo técnico; los créditos individuales y de equipo deben ajustarse según las contribuciones reales.
