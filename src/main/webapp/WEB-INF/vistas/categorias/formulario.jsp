<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="com.sysventas.javasysweb_.model.Categoria" %>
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
    Categoria categoria =
        (Categoria) request.getAttribute("categoria");

    if (categoria == null) {
        categoria = new Categoria(
            0, 0, "", "", "", true
        );
    }

    List<UnidadMedida> unidades =
        (List<UnidadMedida>)
        request.getAttribute("unidadesActivas");

    boolean esEdicion =
        categoria.getIdCategoria() > 0;
%>

<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>
        <%= esEdicion ? "Editar" : "Registrar" %>
        Categoría | JavaSysWeb
    </title>

    <link rel="stylesheet"
          href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/modulos.css">

    

    <style>
        .mv-field select {
            display: block;
            width: 100%;
            min-height: 50px;
            padding: 12px 14px;
            border: 2px solid #dce8f6;
            border-radius: 9px;
            background: white;
            color: #17365d;
            font: inherit;
        }

        .mv-field select:focus {
            outline: none;
            border-color: #086bd8;
            box-shadow: 0 0 0 3px rgba(8, 107, 216, 0.10);
        }
    </style>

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
                🇵🇦 La mejor tienda de Panamá 507 🦥
            </span>
        </a>

        <a class="mv-link"
           href="${pageContext.request.contextPath}/categorias">

            ← Volver al listado

        </a>

    </div>

</header>


<!-- CONTENIDO -->

<main class="mv-container mv-main">

    <div class="mv-heading">

        <div>

            <h1>
                <%= esEdicion
                    ? "✏️ Editar categoría"
                    : "➕ Registrar categoría" %>
            </h1>

            <p>
                <%= esEdicion
                    ? "Modifica los datos de la categoría."
                    : "Agrega una categoría al inventario." %>
            </p>

        </div>

    </div>


    <!-- FORMULARIO -->

    <section class="mv-panel mv-form">

        <% if (request.getAttribute("error") != null) { %>

            <div class="mv-notice mv-notice-error"
                 role="alert">

                <%= escapar(
                    request.getAttribute("error").toString()
                ) %>

            </div>

        <% } %>


        <form
            action="${pageContext.request.contextPath}/categorias"
            method="post">

            <input type="hidden"
                   name="accion"
                   value="guardar">

            <input type="hidden"
                   name="idCategoria"
                   value="<%= categoria.getIdCategoria() %>">

            <input type="hidden"
                   name="csrfToken"
                   value="${sessionScope.csrfCategorias}">


            <!-- NOMBRE DE CATEGORÍA -->

            <div class="mv-field">

                <label for="nombreCategoria">
                    Nombre de la categoría *
                </label>

                <input
                    type="text"
                    id="nombreCategoria"
                    name="nombreCategoria"
                    maxlength="100"
                    placeholder="Ejemplo: Papelería"
                    value="<%= escapar(
                        categoria.getNombreCategoria()
                    ) %>"
                    required>

                <div class="mv-help">
                    Máximo 100 caracteres.
                </div>

            </div>


            <!-- UNIDAD DE MEDIDA -->

            <div class="mv-field">

                <label for="idUnidadMedida">
                    Unidad de medida *
                </label>

                <select id="idUnidadMedida"
                        name="idUnidadMedida"
                        required>

                    <option value="">
                        Selecciona una unidad de medida
                    </option>

                    <% if (unidades != null) { %>

                        <% for (UnidadMedida unidad : unidades) { %>

                            <option
                                value="<%= unidad.getIdUnidadMedida() %>"

                                <%= categoria.getIdUnidadMedida()
                                    == unidad.getIdUnidadMedida()
                                        ? "selected"
                                        : "" %>>

                                <%= escapar(
                                    unidad.getNombreUnidad()
                                ) %>
                                (<%= escapar(
                                    unidad.getAbreviatura()
                                ) %>)

                            </option>

                        <% } %>

                    <% } %>

                </select>

                <div class="mv-help">
                    Las unidades se consultan directamente
                    desde SQL Server. Solo aparecen las activas.
                </div>

            </div>


            <!-- DESCRIPCIÓN -->

            <div class="mv-field">

                <label for="descripcion">
                    Descripción
                </label>

                <input
                    type="text"
                    id="descripcion"
                    name="descripcion"
                    maxlength="250"
                    placeholder="Ejemplo: Artículos escolares y de oficina"
                    value="<%= escapar(
                        categoria.getDescripcion()
                    ) %>">

                <div class="mv-help">
                    Máximo 250 caracteres.
                </div>

            </div>


            <!-- ESTADO -->

            <% if (esEdicion) { %>

                <div class="mv-field">

                    <label>Estado actual</label>

                    <% if (categoria.isActivo()) { %>

                        <span class="mv-badge mv-active">
                            Activo
                        </span>

                    <% } else { %>

                        <span class="mv-badge mv-inactive">
                            Inactivo
                        </span>

                    <% } %>

                </div>

            <% } %>


            <!-- BOTONES -->

            <div class="mv-actions">

                <button
                    type="submit"
                    class="mv-btn mv-btn-primary"
                    <%= (unidades == null || unidades.isEmpty())
                        ? "disabled" : "" %>>

                    <%= esEdicion
                        ? "Guardar cambios"
                        : "Registrar categoría" %>

                </button>

                <a class="mv-btn mv-btn-light"
                   href="${pageContext.request.contextPath}/categorias">

                    Cancelar

                </a>

            </div>

        </form>

    </section>

</main>


<footer class="mv-footer">

    © 2026 JavaSysWeb |
    La mejor tienda de Panamá 507 🇵🇦

</footer>

</body>
</html>