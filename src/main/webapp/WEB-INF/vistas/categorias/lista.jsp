
<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="com.sysventas.javasysweb_.model.Categoria" %>

<%!
    // Evitar que los datos se interpreten como HTML.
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
    List<Categoria> categorias =
        (List<Categoria>)
        request.getAttribute("categorias");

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

    <title>Categorías | JavaSysWeb</title>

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


<!-- CONTENIDO -->

<main class="mv-container mv-main">

    <div class="mv-heading">

        <div>

            <h1>📦 Gestión de Categorías</h1>

            <p>
                Organiza las categorías de los productos
                y sus unidades de medida.
            </p>

        </div>

        <% if (esAdministrador) { %>

            <a class="mv-btn mv-btn-primary"
               href="${pageContext.request.contextPath}/categorias?accion=nuevo">

                + Nueva categoría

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


    <!-- TABLA DE CATEGORÍAS -->

    <section class="mv-panel">

        <div class="mv-table-wrapper">

            <table class="mv-table">

                <thead>

                <tr>
                    <th>ID</th>
                    <th>Categoría</th>
                    <th>Unidad de medida</th>
                    <th>Descripción</th>
                    <th>Estado</th>

                    <% if (esAdministrador) { %>
                        <th>Acciones</th>
                    <% } %>
                </tr>

                </thead>

                <tbody>

                <% if (categorias == null ||
                       categorias.isEmpty()) { %>

                    <tr>
                        <td colspan="<%= esAdministrador ? 6 : 5 %>"
                            class="mv-empty">

                            No hay categorías registradas.

                        </td>
                    </tr>

                <% } else { %>

                    <% for (Categoria categoria : categorias) { %>

                        <tr>

                            <td>
                                <%= categoria.getIdCategoria() %>
                            </td>

                            <td>
                                <strong>
                                    <%= escapar(
                                        categoria.getNombreCategoria()
                                    ) %>
                                </strong>
                            </td>

                            <td>
                                <%= escapar(
                                    categoria.getNombreUnidad()
                                ) %>
                            </td>

                            <td>
                                <%= escapar(
                                    categoria.getDescripcion()
                                ) %>
                            </td>

                            <td>

                                <% if (categoria.isActivo()) { %>

                                    <span class="mv-badge mv-active">
                                        Activo
                                    </span>

                                <% } else { %>

                                    <span class="mv-badge mv-inactive">
                                        Inactivo
                                    </span>

                                <% } %>

                            </td>


                            <!-- ACCIONES SOLO PARA ADMINISTRADOR -->

                            <% if (esAdministrador) { %>

                                <td>

                                    <div class="mv-actions">

                                        <!-- EDITAR -->

                                        <a class="mv-btn mv-btn-light"
                                           href="${pageContext.request.contextPath}/categorias?accion=editar&amp;id=<%= categoria.getIdCategoria() %>">

                                            Editar

                                        </a>


                                        <!-- DESACTIVAR -->

                                        <% if (categoria.isActivo()) { %>

                                            <form
                                                action="${pageContext.request.contextPath}/categorias"
                                                method="post"
                                                onsubmit="return confirm('¿Seguro que deseas desactivar esta categoría?');">

                                                <input type="hidden"
                                                       name="accion"
                                                       value="desactivar">

                                                <input type="hidden"
                                                       name="idCategoria"
                                                       value="<%= categoria.getIdCategoria() %>">

                                                <input type="hidden"
                                                       name="csrfToken"
                                                       value="${sessionScope.csrfCategorias}">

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


<!-- PIE DE PÁGINA -->

<footer class="mv-footer">

    © 2026 JavaSysWeb |
    Gestión de Inventario 🇵🇦 🦜

</footer>

</body>
</html>

