
<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="com.sysventas.javasysweb_.model.MetodoPago" %>

<%!
    // Escapar texto antes de mostrarlo como HTML.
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
    List<MetodoPago> metodos =
        (List<MetodoPago>)
        request.getAttribute("metodosPago");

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

    <title>Métodos de Pago | JavaSysWeb</title>

    <link rel="stylesheet"
          href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/modulos.css">
    <!-- Tema común JavaSysWeb 507: morado y dorado -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tema507.css?v=507-final">
</head>

<body class="mv-page">

<!-- ENCABEZADO -->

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

<!-- CONTENIDO PRINCIPAL -->

<main class="mv-container mv-main">

    <div class="mv-heading">

        <div>
            <h1>💳 Gestión de Métodos de Pago</h1>

            <p>
                Administra las formas de pago
                disponibles en nuestra tienda.
            </p>
        </div>

        <% if (esAdministrador) { %>

            <a class="mv-btn mv-btn-primary"
               href="${pageContext.request.contextPath}/metodos-pago?accion=nuevo">
                + Nuevo método de pago
            </a>

        <% } %>

    </div>

    <!-- MENSAJE DE ÉXITO -->

    <% if (request.getAttribute("mensaje") != null) { %>

        <div class="mv-notice mv-notice-success"
             role="status">
            <%= escapar(
                request.getAttribute("mensaje").toString()
            ) %>
        </div>

    <% } %>

    <!-- MENSAJE DE ERROR -->

    <% if (request.getAttribute("error") != null) { %>

        <div class="mv-notice mv-notice-error"
             role="alert">
            <%= escapar(
                request.getAttribute("error").toString()
            ) %>
        </div>

    <% } %>

    <!-- TABLA -->

    <section class="mv-panel">

        <div class="mv-table-wrapper">

            <table class="mv-table">

                <thead>

                <tr>
                    <th>ID</th>
                    <th>Método de pago</th>
                    <th>Descripción</th>
                    <th>Estado</th>

                    <% if (esAdministrador) { %>
                        <th>Acciones</th>
                    <% } %>
                </tr>

                </thead>

                <tbody>

                <% if (metodos == null ||
                       metodos.isEmpty()) { %>

                    <tr>
                        <td colspan="<%= esAdministrador ? 5 : 4 %>"
                            class="mv-empty">
                            No hay métodos de pago registrados.
                        </td>
                    </tr>

                <% } else { %>

                    <% for (MetodoPago metodo : metodos) { %>

                        <tr>

                            <!-- ID -->

                            <td>
                                <%= metodo.getIdMetodoPago() %>
                            </td>

                            <!-- NOMBRE -->

                            <td>
                                <strong>
                                    <%= escapar(
                                        metodo.getNombreMetodo()
                                    ) %>
                                </strong>
                            </td>

                            <!-- DESCRIPCIÓN -->

                            <td>
                                <%= escapar(
                                    metodo.getDescripcion()
                                ) %>
                            </td>

                            <!-- ESTADO -->

                            <td>

                                <% if (metodo.isActivo()) { %>

                                    <span class="mv-badge mv-active">
                                        Activo
                                    </span>

                                <% } else { %>

                                    <span class="mv-badge mv-inactive">
                                        Inactivo
                                    </span>

                                <% } %>

                            </td>

                            <!-- ACCIONES -->

                            <% if (esAdministrador) { %>

                                <td>

                                    <div class="mv-actions">

                                        <!-- EDITAR -->

                                        <a class="mv-btn mv-btn-light"
                                           href="${pageContext.request.contextPath}/metodos-pago?accion=editar&amp;id=<%= metodo.getIdMetodoPago() %>">
                                            Editar
                                        </a>

                                        <!-- DESACTIVAR -->

                                        <% if (metodo.isActivo()) { %>

                                            <form
                                                action="${pageContext.request.contextPath}/metodos-pago"
                                                method="post"
                                                onsubmit="return confirm('¿Seguro que deseas desactivar este método de pago?');">

                                                <input type="hidden"
                                                       name="accion"
                                                       value="desactivar">

                                                <input type="hidden"
                                                       name="idMetodoPago"
                                                       value="<%= metodo.getIdMetodoPago() %>">

                                                <input type="hidden"
                                                       name="csrfToken"
                                                       value="${sessionScope.csrfMetodosPago}">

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
    © 2026 JavaSysWeb |
    Gestión de Inventario 🇵🇦 🦜
</footer>

</body>
</html>
