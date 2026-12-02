<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sysventas.javasysweb_.model.ResumenDashboard" %>

<%
    ResumenDashboard resumenDashboard =
            (ResumenDashboard) request.getAttribute("resumenDashboard");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Panel principal | JavaSysWeb 507</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>

    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap"
          rel="stylesheet">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/panel.css">

    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tema507.css">
</head>

<body class="pg-body">

<div class="pg-app">

    <!-- ENCABEZADO -->
    <header class="pg-header">
        <div class="pg-container pg-header-content">

            <a class="pg-brand"
               href="${pageContext.request.contextPath}/inicio">

                <span class="pg-brand-icon">🛒</span>

                <span>
                    <strong>JavaSys<span>Web</span></strong>
                    <small>La mejor tienda de Panamá 507 🇵🇦</small>
                </span>
            </a>

            <div class="pg-header-actions">

                <span class="pg-role">
                    👤 ${rolSeguro}
                </span>

                <form action="${pageContext.request.contextPath}/salir"
                      method="post">

                    <input type="hidden"
                           name="csrfToken"
                           value="${sessionScope.csrfLogout}">

                    <button type="submit" class="pg-logout">
                        Cerrar sesión
                    </button>
                </form>
            </div>
        </div>
    </header>

    <!-- CONTENIDO -->
    <main class="pg-container pg-main">

        <div class="pg-breadcrumb">
            Inicio <span>/</span> Panel principal
        </div>

        <!-- BIENVENIDA -->
        <section class="pg-hero" aria-labelledby="titulo-panel">

            <div class="pg-hero-copy">

                <div class="pg-kicker">
                    <span class="pg-dot"></span>
                    ${rolSeguro eq 'Empleado' ? 'PANEL DE CONSULTA' : 'PANEL ADMINISTRATIVO'}
                </div>

                <h1 id="titulo-panel">
                    ¡Bienvenido,
                    <span>${nombreSeguro}!</span>
                </h1>

                <p>
                    ${rolSeguro eq 'Empleado'
                      ? 'Consulta el inventario, los productos y las formas de pago de nuestra tienda.'
                      : 'Administra tu inventario, organiza productos y consulta los métodos de pago de tu tienda.'}
                </p>

                <div class="pg-hero-tags">
                    <span>🔒 Sesión protegida</span>
                    <span>📦 Inventario</span>
                    <span>🇵🇦 Panamá 507</span>
                </div>
            </div>

            <div class="pg-hero-summary">

                <div class="pg-summary-label">
                    Tu espacio de trabajo ✨
                </div>

                <div class="pg-summary-number">
                    7
                    <span>módulos de gestión</span>
                </div>

                <div class="pg-summary-divider"></div>

                <div class="pg-summary-foot">
                    Unidades · Categorías · Productos · Pagos · Movimientos · Reposición · Mermas
                </div>

                <span class="pg-hero-animal pg-animal-one">🦜</span>
                <span class="pg-hero-animal pg-animal-two">🦥</span>
            </div>
        </section>

        <!-- ESTADÍSTICAS REALES -->
        <section class="pg-stats"
                 aria-labelledby="titulo-estadisticas">

            <div class="pg-section-heading">

                <div>
                    <span class="pg-eyebrow">
                        INVENTARIO EN SQL SERVER
                    </span>

                    <h2 id="titulo-estadisticas">
                        Resumen del inventario
                    </h2>

                    <p>
                        Información actualizada cada vez
                        que visitas o recargas esta página.
                    </p>
                </div>

                <span class="pg-stats-source">
                    ● Datos de JavaVentasDB
                </span>
            </div>

            <% if (resumenDashboard != null) { %>

                <div class="pg-stats-grid">

                    <!-- PRODUCTOS ACTIVOS -->
                    <article class="pg-stat-card">

                        <span class="pg-stat-icon">📦</span>

                        <strong class="pg-stat-value">
                            <%= resumenDashboard.getProductosActivos() %>
                        </strong>

                        <h3>Productos activos</h3>

                        <p>
                            Artículos disponibles en el inventario.
                        </p>
                    </article>

                    <!-- STOCK BAJO -->
                    <article class="pg-stat-card <%= resumenDashboard.getProductosStockBajo() > 0 ? "pg-stat-warning" : "" %>">

                        <span class="pg-stat-icon">⚠️</span>

                        <strong class="pg-stat-value">
                            <%= resumenDashboard.getProductosStockBajo() %>
                        </strong>

                        <h3>Productos con stock bajo</h3>

                        <p>
                            Productos activos cuya cantidad es igual o inferior a su stock mínimo configurado.
                        </p>
                    </article>

                    <!-- CATEGORÍAS -->
                    <article class="pg-stat-card">

                        <span class="pg-stat-icon">🗂️</span>

                        <strong class="pg-stat-value">
                            <%= resumenDashboard.getCategoriasActivas() %>
                        </strong>

                        <h3>Categorías activas</h3>

                        <p>
                            Clasificaciones disponibles en la tienda.
                        </p>
                    </article>

                    <!-- UNIDADES -->
                    <article class="pg-stat-card">

                        <span class="pg-stat-icon">📏</span>

                        <strong class="pg-stat-value">
                            <%= resumenDashboard.getUnidadesActivas() %>
                        </strong>

                        <h3>Unidades de medida</h3>

                        <p>
                            Unidades activas para los productos.
                        </p>
                    </article>

                    <!-- MÉTODOS DE PAGO -->
                    <article class="pg-stat-card">

                        <span class="pg-stat-icon">💳</span>

                        <strong class="pg-stat-value">
                            <%= resumenDashboard.getMetodosPagoActivos() %>
                        </strong>

                        <h3>Métodos de pago</h3>

                        <p>
                            Formas de pago activas registradas.
                        </p>
                    </article>

                    <!-- VALOR DEL INVENTARIO -->
                    <article class="pg-stat-card pg-stat-featured">

                        <span class="pg-stat-icon">💰</span>

                        <strong class="pg-stat-value">
                            B/. <%= String.format(
                                java.util.Locale.US,
                                "%,.2f",
                                resumenDashboard.getValorInventarioCosto()
                            ) %>
                        </strong>

                        <h3>Valor del inventario</h3>

                        <p>
                            Valor de los productos activos
                            a precio de compra.
                        </p>
                    </article>

                </div>

            <% } else { %>

                <div class="pg-stats-error" role="alert">

                    ⚠️ No se pudieron cargar los indicadores
                    desde SQL Server.

                    Comprueba la conexión y el procedimiento
                    sp_Dashboard_Resumen.
                </div>

            <% } %>
        </section>

        <!-- MÓDULOS DEL SISTEMA -->
        <section class="pg-modules"
                 aria-labelledby="titulo-modulos">

            <div class="pg-section-heading">

                <div>
                    <span class="pg-eyebrow">
                        CENTRO DE OPERACIONES
                    </span>

                    <h2 id="titulo-modulos">
                        Módulos del sistema
                    </h2>

                    <p>
                        Selecciona un módulo para consultar
                        sus registros y realizar las operaciones
                        permitidas para tu rol.
                    </p>
                </div>

                <span class="pg-section-count">
                    7 módulos disponibles
                </span>
            </div>

            <div class="pg-card-grid">

                <!-- UNIDADES -->
                <a class="pg-module-card"
                   href="${pageContext.request.contextPath}/unidades">

                    <div class="pg-module-top">
                        <span class="pg-module-icon pg-icon-blue">📏</span>
                        <span class="pg-card-arrow">↗</span>
                    </div>

                    <h3>Unidades de medida</h3>

                    <p>
                        Administra las unidades que utilizan
                        tus categorías y productos.
                    </p>

                    <span class="pg-card-action">
                        Abrir módulo →
                    </span>
                </a>

                <!-- CATEGORÍAS -->
                <a class="pg-module-card"
                   href="${pageContext.request.contextPath}/categorias">

                    <div class="pg-module-top">
                        <span class="pg-module-icon pg-icon-purple">🗂️</span>
                        <span class="pg-card-arrow">↗</span>
                    </div>

                    <h3>Categorías</h3>

                    <p>
                        Organiza el catálogo y vincula
                        cada categoría con su unidad.
                    </p>

                    <span class="pg-card-action">
                        Abrir módulo →
                    </span>
                </a>

                <!-- PRODUCTOS -->
                <a class="pg-module-card"
                   href="${pageContext.request.contextPath}/productos">

                    <div class="pg-module-top">
                        <span class="pg-module-icon pg-icon-green">📦</span>
                        <span class="pg-card-arrow">↗</span>
                    </div>

                    <h3>Productos e inventario</h3>

                    <p>
                        Consulta códigos, existencias,
                        precios de compra y venta.
                    </p>

                    <span class="pg-card-action">
                        Abrir módulo →
                    </span>
                </a>

                <!-- MÉTODOS DE PAGO -->
                <a class="pg-module-card"
                   href="${pageContext.request.contextPath}/metodos-pago">

                    <div class="pg-module-top">
                        <span class="pg-module-icon pg-icon-orange">💳</span>
                        <span class="pg-card-arrow">↗</span>
                    </div>

                    <h3>Métodos de pago</h3>

                    <p>
                        Gestiona las opciones de pago
                        disponibles en la tienda.
                    </p>

                    <span class="pg-card-action">
                        Abrir módulo →
                    </span>
                </a>

                <!-- QUINTO MÓDULO: MOVIMIENTOS DE INVENTARIO -->
                <a class="pg-module-card"
                   href="${pageContext.request.contextPath}/movimientos">

                    <div class="pg-module-top">
                        <span class="pg-module-icon pg-icon-blue" aria-hidden="true">📊</span>
                        <span class="pg-card-arrow" aria-hidden="true">↗</span>
                    </div>

                    <h3>Movimientos de inventario</h3>

                    <p>
                        Registra entradas y salidas de mercancía,
                        actualiza las existencias y consulta
                        el historial de operaciones.
                    </p>

                    <span class="pg-card-action">Abrir módulo →</span>
                </a>

                <!-- SEXTO MÓDULO: REPOSICIÓN INTELIGENTE -->
                <a class="pg-module-card"
                   href="${pageContext.request.contextPath}/reposicion">

                    <div class="pg-module-top">
                        <span class="pg-module-icon pg-icon-green" aria-hidden="true">📦</span>
                        <span class="pg-card-arrow" aria-hidden="true">↗</span>
                    </div>

                    <h3>Reposición Inteligente</h3>

                    <p>
                        Detecta productos con stock bajo,
                        recomienda cuánto reponer y calcula
                        el costo estimado de compra.
                    </p>

                    <span class="pg-card-action">Abrir módulo →</span>
                </a>

                <!-- SÉPTIMO MÓDULO: MERMAS Y PÉRDIDAS -->
                <a class="pg-module-card"
                   href="${pageContext.request.contextPath}/mermas">

                    <div class="pg-module-top">
                        <span class="pg-module-icon pg-icon-orange" aria-hidden="true">📉</span>
                        <span class="pg-card-arrow" aria-hidden="true">↗</span>
                    </div>

                    <h3>Mermas y Pérdidas</h3>

                    <p>
                        Registra roturas, vencimientos y pérdidas
                        de mercancía. Consulta sus causas y el
                        historial de ajustes de existencias.
                    </p>

                    <span class="pg-card-action">Abrir módulo →</span>
                </a>

            </div>
        </section>

        <!-- INFORMACIÓN DE SEGURIDAD -->
        <aside class="pg-info-bar">

            <span class="pg-info-symbol">🛡️</span>

            <div>
                <strong>Acceso según tu perfil</strong>

                <p>
                    Las consultas están disponibles para usuarios
                    autenticados. Registrar, editar y desactivar
                    requiere el rol Administrador.
                </p>
            </div>

            <span class="pg-info-decoration">🌿 🐸</span>
        </aside>

    </main>

    <!-- PIE DE PÁGINA -->
    <footer class="pg-footer">

        <div class="pg-container pg-footer-content">

            <span>
                © 2026 JavaSysWeb · Tienda Panamá 507
            </span>

            <span>
                Hecho con Java, JSP y SQL Server 🇵🇦
            </span>

        </div>
    </footer>

</div>

</body>
</html>
