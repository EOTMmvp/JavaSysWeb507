
<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="com.sysventas.javasysweb_.model.UnidadMedida" %>

<%!
    private String escapar(String texto) {
        if (texto == null) return "";

        return texto.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    UnidadMedida unidad =
        (UnidadMedida) request.getAttribute("unidad");

    if (unidad == null) {
        unidad = new UnidadMedida(0, "", "", true);
    }

    boolean esEdicion =
        unidad.getIdUnidadMedida() > 0;
%>

<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>
        <%= esEdicion ? "Editar" : "Registrar" %>
        unidad | JavaSysWeb
    </title>

    <link rel="stylesheet"
          href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/modulos.css">
    <!-- Tema común JavaSysWeb 507: morado y dorado -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tema507.css?v=507-final">
</head>

<body class="mv-page">

<header class="mv-header">

    <div class="mv-container mv-header-inner">

        <a class="mv-brand-home" href="${pageContext.request.contextPath}/inicio" aria-label="JavaSysWeb 507: volver al panel principal">
            <div class="mv-brand">
                🛒 JavaSys<span>Web</span>
            </div>

            <span class="mv-tagline">
                🇵🇦 La mejor tienda de Panamá 507 🦥
            </span>
        </a>

        <a class="mv-link"
           href="${pageContext.request.contextPath}/unidades">
            ← Volver al listado
        </a>

    </div>

</header>

<main class="mv-container mv-main">

    <div class="mv-heading">

        <div>

            <h1>
                <%= esEdicion
                    ? "✏️ Editar unidad"
                    : "➕ Registrar unidad" %>
            </h1>

            <p>
                <%= esEdicion
                    ? "Modifica la información de la unidad."
                    : "Agrega una nueva unidad al inventario." %>
            </p>

        </div>

    </div>

    <section class="mv-panel mv-form">

        <% if (request.getAttribute("error") != null) { %>

            <div class="mv-notice mv-notice-error"
                 role="alert">
                <%= escapar(
                    request.getAttribute("error").toString()
                ) %>
            </div>

        <% } %>

        <form action="${pageContext.request.contextPath}/unidades"
              method="post">

            <input type="hidden"
                   name="accion"
                   value="guardar">

            <input type="hidden"
                   name="idUnidadMedida"
                   value="<%= unidad.getIdUnidadMedida() %>">

            <input type="hidden"
                   name="csrfToken"
                   value="${sessionScope.csrfUnidades}">

            <div class="mv-field">

                <label for="nombreUnidad">
                    Nombre de la unidad *
                </label>

                <input type="text"
                       id="nombreUnidad"
                       name="nombreUnidad"
                       maxlength="60"
                       placeholder="Ejemplo: Caja"
                       value="<%= escapar(
                           unidad.getNombreUnidad()
                       ) %>"
                       required>

                <div class="mv-help">
                    Máximo 60 caracteres.
                </div>

            </div>

            <div class="mv-field">

                <label for="abreviatura">
                    Abreviatura *
                </label>

                <input type="text"
                       id="abreviatura"
                       name="abreviatura"
                       maxlength="15"
                       placeholder="Ejemplo: cj"
                       value="<%= escapar(
                           unidad.getAbreviatura()
                       ) %>"
                       required>

                <div class="mv-help">
                    Máximo 15 caracteres.
                </div>

            </div>

            <% if (esEdicion) { %>

                <p>
                    Estado actual:
                    <strong>
                        <%= unidad.isActivo()
                            ? "Activo"
                            : "Inactivo" %>
                    </strong>
                </p>

            <% } %>

            <div class="mv-actions">

                <button type="submit"
                        class="mv-btn mv-btn-primary">
                    <%= esEdicion
                        ? "Guardar cambios"
                        : "Registrar unidad" %>
                </button>

                <a class="mv-btn mv-btn-light"
                   href="${pageContext.request.contextPath}/unidades">
                    Cancelar
                </a>

            </div>

        </form>

    </section>

</main>

<footer class="mv-footer">
    © 2026 JavaSysWeb | Tienda Panamá 507 🇵🇦
</footer>

</body>
</html>
