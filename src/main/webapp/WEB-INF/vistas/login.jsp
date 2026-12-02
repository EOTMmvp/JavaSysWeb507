
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>JavaSysWeb | Tienda Panamá 507</title>

    <!-- Tipografía -->
    <link rel="preconnect"
          href="https://fonts.googleapis.com">

    <link rel="preconnect"
          href="https://fonts.gstatic.com"
          crossorigin>

    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap"
          rel="stylesheet">

    <!-- Estilos del sistema -->
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/estilos.css">

    <!-- Tema común JavaSysWeb 507: morado y dorado -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tema507.css?v=507-final">
</head>

<body class="login-page">

    <!-- ENCABEZADO PRINCIPAL -->
    <header class="encabezado">

        <div class="marca">

            <div class="icono-carrito">
                🛒
            </div>

            <div class="marca-texto">

                <h1>
                    <span class="nombre-azul">JavaSys</span><span class="nombre-oscuro">Web</span>
                </h1>

                <p>Sistema de Gestión de Inventario</p>

                <span class="slogan">
                    🇵🇦 La mejor tienda de Panamá 507
                </span>

            </div>

        </div>

    </header>


    <!-- CONTENIDO PRINCIPAL -->
    <main>

        <section class="formulario">

            <!-- ANIMALITOS DECORATIVOS -->
            <span class="animalito animal-1"
                  aria-hidden="true">🦥</span>

            <span class="animalito animal-2"
                  aria-hidden="true">🦜</span>

            <span class="animalito animal-3"
                  aria-hidden="true">🐆</span>

            <span class="animalito animal-4"
                  aria-hidden="true">🐸</span>


            <!-- TITULO DEL FORMULARIO -->
            <h2>¡Bienvenido de nuevo!</h2>

            <p>
                Inicia sesión para administrar
                nuestra tienda de Panamá.
            </p>


            <!-- MENSAJES DE ERROR -->
            <% if (request.getAttribute("error") != null) { %>

                <div class="mensaje-error" role="alert">
                    <%= request.getAttribute("error") %>
                </div>

            <% } %>


            <!-- MENSAJES DE EXITO -->
            <% if (request.getAttribute("aviso") != null) { %>

                <div class="mensaje-aviso" role="status">
                    <%= request.getAttribute("aviso") %>
                </div>

            <% } %>


            <!-- FORMULARIO CONECTADO AL SERVLET -->
            <form
                action="${pageContext.request.contextPath}/login"
                method="post">

                <!-- NOMBRE DE USUARIO -->
                <div class="grupo-campo">

                    <span class="contenedor-icono"
                          aria-hidden="true">
                        👤
                    </span>

                    <input
                        type="text"
                        id="nombreUsuario"
                        name="nombreUsuario"
                        placeholder="Nombre de usuario"
                        autocomplete="username"
                        aria-label="Nombre de usuario"
                        maxlength="50"
                        required>

                </div>


                <!-- CONTRASEÑA -->
                <div class="grupo-campo">

                    <span class="contenedor-icono"
                          aria-hidden="true">
                        🔒
                    </span>

                    <input
                        type="password"
                        id="clave"
                        name="clave"
                        placeholder="Contraseña"
                        autocomplete="current-password"
                        aria-label="Contraseña"
                        required>

                    <!-- MOSTRAR U OCULTAR CONTRASEÑA -->
                    <button
                        type="button"
                        class="boton-ver-clave"
                        id="btnMostrarClave"
                        aria-label="Mostrar contraseña"
                        title="Mostrar contraseña"
                        aria-pressed="false">

                        👁️

                    </button>

                </div>


                <!-- BOTON INGRESAR -->
                <button type="submit">
                    Ingresar al sistema
                </button>

            </form>

        </section>

    </main>


    <!-- PIE DE PAGINA -->
    <footer>

        <p>
            © 2026 JavaSysWeb |
            La mejor tienda de Panamá 507 🇵🇦
        </p>

    </footer>


    <!-- FUNCION MOSTRAR CONTRASEÑA -->
    <script>

        const campoClave =
            document.getElementById("clave");

        const botonMostrar =
            document.getElementById("btnMostrarClave");

        botonMostrar.addEventListener("click", function () {

            const estaOculta =
                campoClave.type === "password";

            campoClave.type =
                estaOculta ? "text" : "password";

            botonMostrar.textContent =
                estaOculta ? "🙈" : "👁️";

            botonMostrar.setAttribute(
                "aria-label",
                estaOculta
                    ? "Ocultar contraseña"
                    : "Mostrar contraseña"
            );

            botonMostrar.setAttribute(
                "aria-pressed",
                String(estaOculta)
            );

            botonMostrar.title =
                estaOculta
                    ? "Ocultar contraseña"
                    : "Mostrar contraseña";

        });

    </script>

</body>
</html>
