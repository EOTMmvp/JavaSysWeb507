<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.util.List" %>
<%@ page import="com.sysventas.javasysweb_.model.Producto" %>
<%@ page import="com.sysventas.javasysweb_.model.MovimientoInventario" %>


<%!
    private String escapar(String dato) {
        if (dato == null) return "";
        return dato.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private String decimal(BigDecimal valor) {
        return valor == null ? "0.000" : valor.toPlainString();
    }
%>

<%
    @SuppressWarnings("unchecked")
    List<Producto> productos = (List<Producto>) request.getAttribute("productos");
    @SuppressWarnings("unchecked")
    List<MovimientoInventario> movimientos =
            (List<MovimientoInventario>) request.getAttribute("movimientos");
    if (productos == null) productos = Collections.emptyList();
    if (movimientos == null) movimientos = Collections.emptyList();

    boolean esAdministrador = Boolean.TRUE.equals(request.getAttribute("esAdministrador"));
    String contexto = request.getContextPath();
    String csrf = (String) session.getAttribute("csrfMovimientos");
    String mensaje = (String) request.getAttribute("mensaje");
    String error = (String) request.getAttribute("error");

    String filtroFechaInicio = (String) request.getAttribute("filtroFechaInicio");
    String filtroFechaFin = (String) request.getAttribute("filtroFechaFin");
    String filtroIdProducto = (String) request.getAttribute("filtroIdProducto");
    String filtroTipoMovimiento = (String) request.getAttribute("filtroTipoMovimiento");
    if (filtroFechaInicio == null) filtroFechaInicio = "";
    if (filtroFechaFin == null) filtroFechaFin = "";
    if (filtroIdProducto == null) filtroIdProducto = "";
    if (filtroTipoMovimiento == null) filtroTipoMovimiento = "";

    boolean filtrosActivos = !filtroFechaInicio.isBlank()
            || !filtroFechaFin.isBlank()
            || !filtroIdProducto.isBlank()
            || !filtroTipoMovimiento.isBlank();

    DateTimeFormatter formatoFecha = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Movimientos de inventario | JavaSysWeb 507</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= contexto %>/css/movimientos.css">
    <link rel="stylesheet" href="<%= contexto %>/css/movimientos-filtros.css">
    <!-- Tema común JavaSysWeb 507: morado y dorado -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tema507.css?v=507-final">
</head>
<body class="movimientos-page">
<div class="page-shell">
    <header class="site-header">
        <div class="container header-inner">
            <a href="<%= contexto %>/inicio" class="brand">
                <span class="brand-icon" aria-hidden="true">🛒</span>
                <span>
                    <strong>JavaSys<span>Web</span></strong>
                    <small>La mejor tienda de Panamá 507 🇵🇦</small>
                </span>
            </a>
            <a class="back-link" href="<%= contexto %>/inicio">← Volver al panel</a>
        </div>
    </header>

    <main class="container main-content">
        <nav class="breadcrumb" aria-label="Ruta">Inicio / Inventario / Movimientos</nav>

        <div class="page-title-row">
            <div>
                <div class="eyebrow">CONTROL DE EXISTENCIAS · SQL SERVER</div>
                <h1>📦 Movimientos de inventario</h1>
                <p>Registra entradas y salidas y consulta quién realizó cada operación.</p>
            </div>
            <span class="heading-tag">🛡️ Historial de operaciones</span>
        </div>

        <% if (mensaje != null) { %>
            <div class="notice notice-success" role="status"><%= escapar(mensaje) %></div>
        <% } %>
        <% if (error != null) { %>
            <div class="notice notice-error" role="alert"><%= escapar(error) %></div>
        <% } %>

        <% if (esAdministrador) { %>
            <section class="panel form-panel" aria-labelledby="titulo-registrar">
                <div class="panel-heading">
                    <div>
                        <h2 id="titulo-registrar">➕ Registrar movimiento</h2>
                        <p>Las existencias se actualizan automáticamente al confirmar.</p>
                    </div>
                    <span class="pill-admin">Administrador</span>
                </div>

                <form action="<%= contexto %>/movimientos" method="post" id="formMovimiento">
                    <input type="hidden" name="accion" value="registrar">
                    <input type="hidden" name="csrfToken" value="<%= escapar(csrf) %>">

                    <div class="form-grid">
                        <div class="field field-wide">
                            <label for="idProducto">Producto activo *</label>
                            <select id="idProducto" name="idProducto" required>
                                <option value="">Selecciona un producto</option>
                                <% for (Producto p : productos) {
                                    if (!p.isActivo()) continue;
                                %>
                                    <option value="<%= p.getIdProducto() %>"
                                            data-stock="<%= decimal(p.getCantidad()) %>"
                                            data-minimo="<%= decimal(p.getStockMinimo()) %>">
                                        <%= escapar(p.getCodigo()) %> — <%= escapar(p.getDescripcion()) %>
                                    </option>
                                <% } %>
                            </select>
                        </div>

                        <div class="field">
                            <label for="tipoMovimiento">Tipo de movimiento *</label>
                            <select id="tipoMovimiento" name="tipoMovimiento" required>
                                <option value="ENTRADA">📥 Entrada — aumenta existencias</option>
                                <option value="SALIDA">📤 Salida — disminuye existencias</option>
                            </select>
                        </div>

                        <div class="field">
                            <label for="cantidad">Cantidad *</label>
                            <input id="cantidad" name="cantidad" type="number" step="0.001"
                                   min="0.001" max="999999999.999" placeholder="Ej. 5.000" required>
                        </div>

                        <div class="field field-full">
                            <label for="observacion">Motivo u observación</label>
                            <textarea id="observacion" name="observacion" rows="2" maxlength="250"
                                      placeholder="Ej. Reposición semanal de mercancía"></textarea>
                            <small>Opcional. Máximo 250 caracteres.</small>
                        </div>
                    </div>

                    <div class="form-bottom">
                        <div id="vistaPrevia" class="preview" aria-live="polite">
                            Selecciona un producto y escribe la cantidad para visualizar el cambio.
                        </div>
                        <button type="submit" class="button-primary">Registrar movimiento</button>
                    </div>
                </form>
            </section>
        <% } else { %>
            <div class="notice notice-info">
                Tu perfil permite consultar el historial. Solo el Administrador registra movimientos.
            </div>
        <% } %>

        <!-- Resumen estadístico calculado en SQL Server -->
        <jsp:include page="/WEB-INF/vistas/movimientos/resumen-estadisticas.jsp" />

        <!-- REPORTE ESTADISTICO POR PRODUCTO -->
        <jsp:include
            page="/WEB-INF/vistas/movimientos/reporte-productos.jsp" />

        <section class="panel history-panel" aria-labelledby="titulo-historial">
            <div class="panel-heading">
                <div>
                    <h2 id="titulo-historial">🕘 Historial de movimientos</h2>
                    <p>Consulta movimientos por período, producto y tipo de operación.</p>
                </div>
                <span class="pill-count"><%= movimientos.size() %> registros</span>
            </div>

            <!-- Filtros del servidor: conectados al GET del Servlet y al procedimiento SQL. -->
            <form id="formFiltros" class="history-filters" action="<%= contexto %>/movimientos" method="get">
                <div class="filters-heading">
                    <div>
                        <h3>🔎 Buscar y filtrar historial</h3>
                        <p>Los filtros consultan SQL Server; la búsqueda de texto actúa sobre los resultados mostrados.</p>
                    </div>
                    <% if (filtrosActivos) { %>
                        <span class="filters-active-tag">Filtros aplicados</span>
                    <% } %>
                </div>

                <div class="history-filter-grid">
                    <div class="history-filter-field">
                        <label for="filtroFechaInicio">Fecha inicial</label>
                        <input type="date" id="filtroFechaInicio" name="fechaInicio"
                               value="<%= escapar(filtroFechaInicio) %>">
                    </div>
                    <div class="history-filter-field">
                        <label for="filtroFechaFin">Fecha final</label>
                        <input type="date" id="filtroFechaFin" name="fechaFin"
                               value="<%= escapar(filtroFechaFin) %>">
                    </div>
                    <div class="history-filter-field">
                        <label for="filtroProducto">Producto</label>
                        <select id="filtroProducto" name="idProducto">
                            <option value="">Todos los productos</option>
                            <% for (Producto p : productos) { %>
                                <option value="<%= p.getIdProducto() %>"
                                        <%= String.valueOf(p.getIdProducto()).equals(filtroIdProducto) ? "selected" : "" %>>
                                    <%= escapar(p.getCodigo()) %> — <%= escapar(p.getDescripcion()) %>
                                </option>
                            <% } %>
                        </select>
                    </div>
                    <div class="history-filter-field">
                        <label for="filtroTipoMovimiento">Tipo de movimiento</label>
                        <select id="filtroTipoMovimiento" name="tipoMovimiento">
                            <option value="" <%= filtroTipoMovimiento.isBlank() ? "selected" : "" %>>Todos</option>
                            <option value="ENTRADA" <%= "ENTRADA".equalsIgnoreCase(filtroTipoMovimiento) ? "selected" : "" %>>📥 Entradas</option>
                            <option value="SALIDA" <%= "SALIDA".equalsIgnoreCase(filtroTipoMovimiento) ? "selected" : "" %>>📤 Salidas</option>
                        </select>
                    </div>
                </div>

                <div class="filters-actions">
                    <button type="submit" class="button-primary filters-submit">🔎 Aplicar filtros</button>
                    <a class="filters-reset" href="<%= contexto %>/movimientos">↻ Limpiar filtros</a>
                    <button type="button" id="exportarCsv" class="filters-export">⬇ Exportar CSV</button>
                </div>
            </form>

            <div class="search-row history-search">
                <label for="buscarHistorial">Buscar dentro de los resultados</label>
                <input id="buscarHistorial" type="search"
                       placeholder="Producto, usuario, tipo u observación..." autocomplete="off">
                <span id="contadorBusqueda" class="small-counter" role="status" aria-live="polite"></span>
            </div>

            <div class="table-scroll">
                <table class="history-table" id="tablaMovimientos">
                    <thead>
                    <tr>
                        <th>ID</th>
                        <th>Fecha</th>
                        <th>Producto</th>
                        <th>Tipo</th>
                        <th>Cantidad</th>
                        <th>Antes</th>
                        <th>Después</th>
                        <th>Usuario</th>
                        <th>Observación</th>
                    </tr>
                    </thead>
                    <tbody>
                    <% if (movimientos.isEmpty()) { %>
                        <tr><td colspan="9" class="empty-message">
                            No se encontraron movimientos para los filtros seleccionados.
                        </td></tr>
                    <% } else {
                        for (MovimientoInventario m : movimientos) { %>
                            <tr class="history-row">
                                <td><%= m.getIdMovimiento() %></td>
                                <td><%= m.getFechaMovimiento() == null ? "—" : escapar(m.getFechaMovimiento().format(formatoFecha)) %></td>
                                <td><strong><%= escapar(m.getNombreProducto()) %></strong><br>
                                    <small><%= escapar(m.getCodigoProducto()) %></small></td>
                                <td><span class="status <%= m.esEntrada() ? "status-entry" : "status-exit" %>">
                                    <%= m.esEntrada() ? "↓ Entrada" : "↑ Salida" %>
                                </span></td>
                                <td><strong><%= m.esEntrada() ? "+" : "−" %><%= decimal(m.getCantidad()) %></strong></td>
                                <td><%= decimal(m.getStockAnterior()) %></td>
                                <td><strong><%= decimal(m.getStockPosterior()) %></strong></td>
                                <td><%= escapar(m.getNombreUsuario()) %></td>
                                <td><%= m.getObservacion() == null || m.getObservacion().isBlank() ? "—" : escapar(m.getObservacion()) %></td>
                            </tr>
                        <% }
                    } %>
                    </tbody>
                </table>
            </div>
            <p id="sinResultadosBusqueda" class="history-empty-search" hidden>
                Ninguna fila coincide con la búsqueda de texto. Prueba con otra palabra.
            </p>
            <div class="table-foot">En celulares, desplaza la tabla horizontalmente para ver todas las columnas.</div>
            <div class="history-footnote">El CSV incluye las filas actualmente visibles, después de aplicar los filtros y la búsqueda.</div>
        </section>
    </main>

    <footer class="footer">© 2026 JavaSysWeb 507 · Gestión de inventario 🇵🇦 🦜 🦥</footer>
</div>

<script>
(function () {
    'use strict';

    // Vista previa y validación del formulario de registro.
    const producto = document.getElementById('idProducto');
    const tipo = document.getElementById('tipoMovimiento');
    const cantidad = document.getElementById('cantidad');
    const previa = document.getElementById('vistaPrevia');
    const formulario = document.getElementById('formMovimiento');

    function actualizarPrevia() {
        if (!producto || !tipo || !cantidad || !previa) return;
        const opcion = producto.selectedOptions[0];
        const disponible = Number(opcion?.dataset.stock);
        const minimo = Number(opcion?.dataset.minimo);
        const cambio = Number(cantidad.value);

        if (!producto.value || !cantidad.value || !Number.isFinite(cambio) || cambio <= 0) {
            previa.textContent = 'Selecciona un producto y escribe la cantidad para visualizar el cambio.';
            previa.classList.remove('preview-error');
            return;
        }

        const salida = tipo.value === 'SALIDA';
        const posterior = disponible + (salida ? -cambio : cambio);

        if (salida && posterior < 0) {
            previa.textContent = 'Existencias insuficientes: disponibles ' +
                disponible.toFixed(3) + ', salida ' + cambio.toFixed(3) + '.';
            previa.classList.add('preview-error');
            return;
        }

        previa.classList.remove('preview-error');
        previa.textContent = 'Antes: ' + disponible.toFixed(3) +
            '  →  Después: ' + posterior.toFixed(3) +
            (posterior <= minimo
                ? '  · ⚠ Stock bajo (mín. ' + minimo.toFixed(3) + ')'
                : '  · Stock normal');
    }

    if (producto && tipo && cantidad && formulario) {
        producto.addEventListener('change', actualizarPrevia);
        tipo.addEventListener('change', actualizarPrevia);
        cantidad.addEventListener('input', actualizarPrevia);
        formulario.addEventListener('submit', function (evento) {
            const opcion = producto.selectedOptions[0];
            if (tipo.value === 'SALIDA' &&
                Number(cantidad.value) > Number(opcion?.dataset.stock)) {
                evento.preventDefault();
                actualizarPrevia();
                return;
            }
            if (!confirm('¿Confirmas este movimiento? Se actualizará el inventario y quedará registrado en el historial.')) {
                evento.preventDefault();
            }
        });
    }

    // Búsqueda instantánea sobre las filas devueltas por SQL Server.
    const buscador = document.getElementById('buscarHistorial');
    const filas = Array.from(document.querySelectorAll('#tablaMovimientos .history-row'));
    const contador = document.getElementById('contadorBusqueda');
    const mensajeBusqueda = document.getElementById('sinResultadosBusqueda');

    function filtrarTexto() {
        if (!buscador) return;
        const consulta = buscador.value.trim().toLocaleLowerCase('es');
        let visibles = 0;
        filas.forEach(function (fila) {
            const coincide = fila.textContent.toLocaleLowerCase('es').includes(consulta);
            fila.hidden = !coincide;
            if (coincide) visibles++;
        });
        if (contador) {
            contador.textContent = 'Mostrando ' + visibles + ' de ' + filas.length + ' movimientos';
        }
        if (mensajeBusqueda) {
            mensajeBusqueda.hidden = (visibles !== 0 || filas.length === 0);
        }
    }

    if (buscador) {
        buscador.addEventListener('input', filtrarTexto);
        filtrarTexto();
    }

    // Exportar exclusivamente las filas visibles del historial a CSV.
    const botonCsv = document.getElementById('exportarCsv');
    if (botonCsv) {
        botonCsv.addEventListener('click', function () {
            const visibles = filas.filter(function (fila) { return !fila.hidden; });
            if (visibles.length === 0) {
                alert('No hay movimientos visibles para exportar.');
                return;
            }

            const encabezados = ['ID', 'Fecha', 'Producto', 'Tipo', 'Cantidad',
                'Stock anterior', 'Stock posterior', 'Usuario', 'Observación'];

            function celdaSegura(texto) {
                let valor = String(texto).replace(/[\r\n]+/g, ' ').trim();
                // Evitar interpretación de fórmulas al abrir CSV en hojas de cálculo.
                if (/^[=+\-@\t]/.test(valor)) valor = "'" + valor;
                return '"' + valor.replace(/"/g, '""') + '"';
            }

            const filasCsv = [encabezados];
            visibles.forEach(function (fila) {
                filasCsv.push(Array.from(fila.cells, function (celda) {
                    return celda.innerText.replace(/\s+/g, ' ').trim();
                }));
            });
            const contenido = '\uFEFF' + filasCsv.map(function (campos) {
                return campos.map(celdaSegura).join(';');
            }).join('\r\n');

            const archivo = new Blob([contenido], { type: 'text/csv;charset=utf-8;' });
            const url = URL.createObjectURL(archivo);
            const enlace = document.createElement('a');
            enlace.href = url;
            enlace.download = 'JavaSysWeb_movimientos_' + new Date().toISOString().slice(0, 10) + '.csv';
            document.body.appendChild(enlace);
            enlace.click();
            enlace.remove();
            setTimeout(function () { URL.revokeObjectURL(url); }, 1000);
        });
    }
}());
</script>
</body>
</html>
