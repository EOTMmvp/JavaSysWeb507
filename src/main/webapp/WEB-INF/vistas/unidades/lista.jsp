
<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="com.sysventas.javasysweb_.model.UnidadMedida" %>

<%!
    // Escapar texto recibido desde la base de datos.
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
    List<UnidadMedida> unidades =
        (List<UnidadMedida>) request.getAttribute("unidades");

    boolean esAdministrador =
        Boolean.TRUE.equals(
            request.getAttribute("esAdministrador")
        );
%>

<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Unidades de Medida | JavaSysWeb</title>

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
                🇵🇦 La mejor tienda de Panamá 507
                🦥 🦜
            </span>
        </a>

        <a class="mv-link"
           href="${pageContext.request.contextPath}/inicio">
            ← Volver al panel
        </a>

    </div>
</header>

<main class="mv-container mv-main">

    <div class="mv-heading">

        <div>
            <h1>📏 Unidades de Medida</h1>

            <p>
                Consulta y administra las unidades
                utilizadas en el inventario.
            </p>
        </div>

        <% if (esAdministrador) { %>

            <a class="mv-btn mv-btn-primary"
               href="${pageContext.request.contextPath}/unidades?accion=nuevo">
                + Nueva unidad
            </a>

        <% } %>

    </div>

    <% if (request.getAttribute("mensaje") != null) { %>

        <div class="mv-notice mv-notice-success"
             role="status">
            <%= escapar(
                request.getAttribute("mensaje").toString()
            ) %>
        </div>

    <% } %>

    <% if (request.getAttribute("error") != null) { %>

        <div class="mv-notice mv-notice-error"
             role="alert">
            <%= escapar(
                request.getAttribute("error").toString()
            ) %>
        </div>

    <% } %>

    <section class="mv-panel">

        <div class="mv-table-wrapper">

            <table class="mv-table">

                <thead>
                <tr>
                    <th>ID</th>
                    <th>Nombre</th>
                    <th>Abreviatura</th>
                    <th>Estado</th>

                    <% if (esAdministrador) { %>
                        <th>Acciones</th>
                    <% } %>
                </tr>
                </thead>

                <tbody>

                <% if (unidades == null ||
                       unidades.isEmpty()) { %>

                    <tr>
                        <td colspan="<%= esAdministrador ? 5 : 4 %>"
                            class="mv-empty">
                            No hay unidades registradas.
                        </td>
                    </tr>

                <% } else { %>

                    <% for (UnidadMedida unidad : unidades) { %>

                        <tr>

                            <td>
                                <%= unidad.getIdUnidadMedida() %>
                            </td>

                            <td>
                                <strong>
                                    <%= escapar(
                                        unidad.getNombreUnidad()
                                    ) %>
                                </strong>
                            </td>

                            <td>
                                <%= escapar(
                                    unidad.getAbreviatura()
                                ) %>
                            </td>

                            <td>

                                <% if (unidad.isActivo()) { %>

                                    <span class="mv-badge mv-active">
                                        Activo
                                    </span>

                                <% } else { %>

                                    <span class="mv-badge mv-inactive">
                                        Inactivo
                                    </span>

                                <% } %>

                            </td>

                            <% if (esAdministrador) { %>

                                <td>
                                    <div class="mv-actions">

                                        <a class="mv-btn mv-btn-light"
                                           href="${pageContext.request.contextPath}/unidades?accion=editar&amp;id=<%= unidad.getIdUnidadMedida() %>">
                                            Editar
                                        </a>

                                        <% if (unidad.isActivo()) { %>

                                            <form action="${pageContext.request.contextPath}/unidades"
                                                  method="post"
                                                  onsubmit="return confirm('¿Desactivar esta unidad?');">

                                                <input type="hidden"
                                                       name="accion"
                                                       value="desactivar">

                                                <input type="hidden"
                                                       name="idUnidadMedida"
                                                       value="<%= unidad.getIdUnidadMedida() %>">

                                                <input type="hidden"
                                                       name="csrfToken"
                                                       value="${sessionScope.csrfUnidades}">

                                                <button type="submit"
                                                        class="mv-btn mv-btn-danger">
                                                    Desactivar
                                                </button>

                                            </form>

                                        <% } %>

                                    </div>
                                </td>

                            <% } %>

                        </tr>

                    <% } %>

                <% } %>

                </tbody>

            </table>

        </div>

    </section>

</main>

<footer class="mv-footer">
    © 2026 JavaSysWeb | Gestión de Inventario 🇵🇦
</footer>

</body>
</html>
