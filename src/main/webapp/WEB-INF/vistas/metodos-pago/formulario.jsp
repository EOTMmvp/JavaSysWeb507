
<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="com.sysventas.javasysweb_.model.MetodoPago" %>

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
    MetodoPago metodo =
        (MetodoPago) request.getAttribute("metodoPago");

    if (metodo == null) {
        metodo = new MetodoPago(0, "", "", true);
    }

    boolean esEdicion =
        metodo.getIdMetodoPago() > 0;
%>

<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>
        <%= esEdicion ? "Editar" : "Registrar" %>
        método de pago | JavaSysWeb
    </title>

    <link rel="stylesheet"
          href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/modulos.css">

    <style>
        .mv-payment-info {
            padding: 15px;
            margin-bottom: 24px;
            background: #f1f7ff;
            border: 1px solid #dce8f6;
            border-radius: 10px;
            color: #527395;
            font-size: 14px;
            line-height: 1.6;
        }

        .mv-section-title {
            margin: 0 0 24px;
            color: #17365d;
            font-size: 18px;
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
           href="${pageContext.request.contextPath}/metodos-pago">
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
                    ? "✏️ Editar método de pago"
                    : "➕ Registrar método de pago" %>
            </h1>

            <p>
                <%= esEdicion
                    ? "Actualiza los datos del método."
                    : "Agrega una nueva forma de pago a la tienda." %>
            </p>

        </div>

    </div>

    <section class="mv-panel mv-form">

        <!-- MENSAJE DE ERROR -->

        <% if (request.getAttribute("error") != null) { %>

            <div class="mv-notice mv-notice-error"
                 role="alert">

                <%= escapar(
                    request.getAttribute("error").toString()
                ) %>

            </div>

        <% } %>

        <!-- INFORMACIÓN -->

        <div class="mv-payment-info">

            💳 Puedes registrar métodos como
            Efectivo, Tarjeta, Yappy,
            Transferencia u otros sistemas
            de pago utilizados por la tienda.

        </div>

        <!-- FORMULARIO -->

        <form
            action="${pageContext.request.contextPath}/metodos-pago"
            method="post">

            <input type="hidden"
                   name="accion"
                   value="guardar">

            <input type="hidden"
                   name="idMetodoPago"
                   value="<%= metodo.getIdMetodoPago() %>">

            <input type="hidden"
                   name="csrfToken"
                   value="${sessionScope.csrfMetodosPago}">

            <h3 class="mv-section-title">
                Información del método
            </h3>

            <!-- NOMBRE -->

            <div class="mv-field">

                <label for="nombreMetodo">
                    Nombre del método de pago *
                </label>

                <input
                    type="text"
                    id="nombreMetodo"
                    name="nombreMetodo"
                    maxlength="60"
                    placeholder="Ejemplo: Pago por QR"
                    value="<%= escapar(
                        metodo.getNombreMetodo()
                    ) %>"
                    required>

                <div class="mv-help">
                    Nombre único, máximo 60 caracteres.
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
                    maxlength="200"
                    placeholder="Ejemplo: Pago mediante código QR"
                    value="<%= escapar(
                        metodo.getDescripcion()
                    ) %>">

                <div class="mv-help">
                    Describe cómo funciona el método.
                    Máximo 200 caracteres.
                </div>

            </div>

            <!-- ESTADO -->

            <% if (esEdicion) { %>

                <div class="mv-field">

                    <label>Estado actual</label>

                    <% if (metodo.isActivo()) { %>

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

                <button type="submit"
                        class="mv-btn mv-btn-primary">

                    <%= esEdicion
                        ? "Guardar cambios"
                        : "Registrar método" %>

                </button>

                <a class="mv-btn mv-btn-light"
                   href="${pageContext.request.contextPath}/metodos-pago">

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
