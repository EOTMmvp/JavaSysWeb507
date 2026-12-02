<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="com.sysventas.javasysweb_.model.Producto" %>
<%@ page import="com.sysventas.javasysweb_.model.MovimientoInventario" %>
<%@ page import="com.sysventas.javasysweb_.model.ReporteMerma" %>

<%!
    private String escapar(String valor) {
        if (valor == null) return "";
        return valor.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private String numero(BigDecimal valor, int decimales) {
        if (valor == null) valor = BigDecimal.ZERO;
        return String.format(Locale.US, "%,." + decimales + "f", valor);
    }

    private String nombreMotivo(String motivo) {
        if (motivo == null) return "Sin especificar";
        switch (motivo) {
            case "ROTURA": return "Rotura";
            case "VENCIMIENTO": return "Vencimiento";
            case "DETERIORO": return "Deterioro";
            case "PERDIDA": return "Pérdida";
            case "OTRO": return "Otro";
            default: return motivo;
        }
    }
%>

<%
    @SuppressWarnings("unchecked")
    List<Producto> productos = (List<Producto>) request.getAttribute("productos");
    @SuppressWarnings("unchecked")
    List<ReporteMerma> reporte = (List<ReporteMerma>) request.getAttribute("reporteMermas");
    @SuppressWarnings("unchecked")
    List<MovimientoInventario> movimientos =
            (List<MovimientoInventario>) request.getAttribute("movimientos");

    if (productos == null) productos = Collections.emptyList();
    if (reporte == null) reporte = Collections.emptyList();
    if (movimientos == null) movimientos = Collections.emptyList();

    Map<Integer, String> nombresUsuarios = new HashMap<>();
    for (MovimientoInventario m : movimientos) {
        if (m.getNombreUsuario() != null) {
            nombresUsuarios.put(m.getIdMovimiento(), m.getNombreUsuario());
        }
    }

    Set<Integer> productosAfectados = new HashSet<>();
    for (ReporteMerma m : reporte) productosAfectados.add(m.getIdProducto());

    BigDecimal costoTotal = (BigDecimal) request.getAttribute("costoTotalMermas");
    BigDecimal cantidadTotal = (BigDecimal) request.getAttribute("cantidadTotalMermas");
    if (costoTotal == null) costoTotal = BigDecimal.ZERO;
    if (cantidadTotal == null) cantidadTotal = BigDecimal.ZERO;

    boolean esAdministrador = Boolean.TRUE.equals(request.getAttribute("esAdministrador"));
    String mensaje = (String) request.getAttribute("mensaje");
    String error = (String) request.getAttribute("error");
    String fechaInicio = (String) request.getAttribute("filtroFechaInicio");
    String fechaFin = (String) request.getAttribute("filtroFechaFin");
    String motivoFiltro = (String) request.getAttribute("filtroMotivo");
    if (fechaInicio == null) fechaInicio = "";
    if (fechaFin == null) fechaFin = "";
    if (motivoFiltro == null) motivoFiltro = "";

    boolean filtrosAplicados = !fechaInicio.isEmpty()
            || !fechaFin.isEmpty() || !motivoFiltro.isEmpty();

    String csrf = (String) session.getAttribute("csrfMermas");
    String contexto = request.getContextPath();
    DateTimeFormatter fechaFormato = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mermas y Pérdidas | JavaSysWeb 507</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { --azul:#0868dc; --oscuro:#123b70; --fondo:#eff4fc; --borde:#d6e4f8; --muted:#6882a6; }
        * { box-sizing:border-box; }
        body { margin:0; background:var(--fondo); color:var(--oscuro); font-family:Montserrat,Arial,sans-serif; }
        a { text-decoration:none; color:inherit; }
        .barra { background:#fff; border-bottom:1px solid var(--borde); padding:22px max(22px,calc((100vw - 1450px)/2)); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:16px; }
        .marca { font-size:23px; font-weight:800; } .marca span { color:var(--azul); }
        .enlaces { display:flex; gap:20px; flex-wrap:wrap; }
        .enlaces a { font-size:13px; font-weight:800; color:var(--azul); }
        .contenedor { max-width:1450px; margin:auto; padding:40px 23px 80px; }
        .etiqueta { letter-spacing:2px; font-size:12px; font-weight:800; color:var(--azul); }
        h1 { font-size:clamp(30px,4vw,44px); margin:15px 0; }
        h2 { font-size:24px; margin:0 0 10px; }
        .descripcion, .subtexto { line-height:1.7; color:var(--muted); }
        .descripcion { font-size:16px; }
        .grid { display:grid; grid-template-columns:repeat(4,minmax(0,1fr)); gap:18px; margin:30px 0; }
        .tarjeta, .panel { background:#fff; border:1px solid var(--borde); border-radius:22px; }
        .tarjeta { padding:25px; min-width:0; }
        .icono { width:60px; height:60px; background:#e8f1ff; border-radius:16px; display:flex; align-items:center; justify-content:center; font-size:25px; margin-bottom:20px; }
        .valor { font-size:36px; font-weight:800; overflow-wrap:anywhere; }
        .tarjeta h3 { font-size:14px; margin:10px 0; }
        .tarjeta p { font-size:12px; color:var(--muted); line-height:1.6; }
        .tarjeta.destacada { color:#fff; border:0; background:linear-gradient(125deg,#14396b,#0968d7); }
        .destacada p { color:#e8f2ff; }
        .panel { padding:32px; margin:25px 0; }
        .panel-cabecera { display:flex; justify-content:space-between; gap:20px; align-items:flex-start; flex-wrap:wrap; }
        .etiqueta-estado { display:inline-block; background:#e8f2ff; color:var(--azul); border-radius:25px; padding:12px 16px; font-size:12px; font-weight:800; }
        .form-grid { display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); gap:20px; margin-top:22px; }
        .filtros-grid { display:grid; grid-template-columns:repeat(4,minmax(0,1fr)); gap:18px; margin-top:22px; }
        .completo { grid-column:1/-1; }
        label { display:block; font-size:13px; font-weight:800; margin-bottom:9px; }
        input,select,textarea { width:100%; min-width:0; border:1px solid #c8dafa; border-radius:12px; padding:16px; font:inherit; font-size:13px; background:#fff; color:var(--oscuro); }
        input:focus,select:focus,textarea:focus { outline:2px solid #a0c7ff; }
        textarea { resize:vertical; min-height:100px; }
        .ayuda { display:block; margin-top:8px; font-size:12px; color:var(--muted); line-height:1.5; }
        .acciones { display:flex; flex-wrap:wrap; align-items:center; gap:12px; margin-top:20px; }
        .boton { background:var(--azul); color:white; display:inline-block; border:0; border-radius:11px; padding:15px 21px; font:inherit; font-size:13px; font-weight:800; cursor:pointer; }
        .boton.claro { background:#e9f2ff; color:var(--azul); }
        .boton.verde { background:#e5f8eb; color:#087444; }
        .boton:disabled { opacity:.55; cursor:not-allowed; }
        .alerta { margin:22px 0; padding:18px; border:1px solid; border-radius:14px; line-height:1.6; font-size:13px; }
        .alerta.exito { color:#086b40; background:#e6f8ed; border-color:#b7e8c8; }
        .alerta.error { color:#a32b37; background:#fff0f1; border-color:#f2c3c8; }
        .nota { background:#edf5ff; border:1px solid #d1e3ff; border-radius:12px; padding:17px; margin-top:18px; color:#375e8d; line-height:1.7; font-size:12px; }
        .tabla-scroll { overflow-x:auto; margin-top:20px; }
        table { border-collapse:collapse; width:100%; min-width:1170px; }
        th { text-align:left; padding:18px 12px; color:var(--oscuro); background:#edf4ff; font-size:12px; }
        td { padding:18px 12px; border-bottom:1px solid #e2ebf8; font-size:12px; vertical-align:middle; }
        .producto { font-weight:800; }
        .codigo { display:block; margin-top:4px; color:var(--muted); font-size:11px; }
        .pastilla { white-space:nowrap; display:inline-block; background:#ffefd4; color:#9f650a; padding:8px 11px; border-radius:25px; font-size:11px; font-weight:800; }
        .perdida { color:#b32b40; font-weight:800; }
        .dinero { font-weight:800; color:#086b40; }
        .busqueda { display:flex; align-items:center; gap:18px; flex-wrap:wrap; margin-top:23px; }
        .busqueda label { margin:0; }
        .busqueda input { max-width:500px; flex:1; }
        .resumen-busqueda { margin-left:auto; font-size:12px; color:var(--muted); }
        .vacio { padding:42px 20px; text-align:center; color:var(--muted); line-height:1.6; }
        .vacio strong { display:block; color:var(--oscuro); margin-bottom:8px; }
        @media(max-width:1050px) { .grid,.filtros-grid { grid-template-columns:repeat(2,minmax(0,1fr)); } }
        @media(max-width:650px) { .contenedor { padding:25px 13px; } .grid,.form-grid,.filtros-grid { grid-template-columns:1fr; } .panel { padding:23px 16px; } .completo { grid-column:auto; } .boton { width:100%; text-align:center; } .busqueda input { max-width:none; flex-basis:100%; } }
    </style>
    <link rel="stylesheet" href="<%= contexto %>/css/tema507.css">
</head>
<body>
<header class="barra">
    <a class="marca" href="<%= contexto %>/inicio">🛒 <span>JavaSys</span>Web 507</a>
    <nav class="enlaces">
        <a href="<%= contexto %>/inicio">Panel principal</a>
        <a href="<%= contexto %>/productos">Productos</a>
        <a href="<%= contexto %>/movimientos">Movimientos</a>
        <a href="<%= contexto %>/reposicion">Reposición</a>
    </nav>
</header>
<main class="contenedor">
    <div class="etiqueta">CONTROL DE EXISTENCIAS · SQL SERVER</div>
    <h1>📉 Mermas y Pérdidas</h1>
    <p class="descripcion">Registra roturas, vencimientos y mercancía perdida. Consulta el impacto económico estimado de cada operación.</p>

    <% if (mensaje != null) { %><div class="alerta exito" role="status">✅ <%= escapar(mensaje) %></div><% } %>
    <% if (error != null) { %><div class="alerta error" role="alert">⚠️ <%= escapar(error) %></div><% } %>

    <section class="grid" aria-label="Resumen económico">
        <article class="tarjeta"><div class="icono">📋</div><div class="valor"><%= reporte.size() %></div><h3>Mermas encontradas</h3><p>Operaciones según los filtros seleccionados.</p></article>
        <article class="tarjeta"><div class="icono">📦</div><div class="valor"><%= productosAfectados.size() %></div><h3>Productos afectados</h3><p>Productos distintos con mermas.</p></article>
        <article class="tarjeta"><div class="icono">📉</div><div class="valor"><%= numero(cantidadTotal, 3) %></div><h3>Cantidad perdida</h3><p>Suma de cantidades; puede mezclar unidades de medida distintas.</p></article>
        <article class="tarjeta destacada"><div class="icono">💰</div><div class="valor">B/. <%= numero(costoTotal, 2) %></div><h3>Costo total estimado</h3><p>Calculado con los precios de compra actuales.</p></article>
    </section>

    <!-- Los graficos se generan a partir de las filas filtradas por SQL Server. -->
    <section class="panel" id="analitica" aria-label="Analisis visual de mermas">
        <div class="analitica-titulo">
            <div>
                <h2>📊 Análisis de pérdidas</h2>
                <p class="subtexto">Distribución, impacto económico y evolución de las mermas de este reporte.</p>
            </div>
            <span class="etiqueta-estado">Datos de SQL Server</span>
        </div>
        <div class="graficos-grid">
            <article class="grafico-card">
                <h3>Mermas por motivo</h3>
                <p>Cantidad de operaciones por causa.</p>
                <div class="dona-grid">
                    <div id="graficoDona" class="grafico-dona" aria-label="Distribucion de mermas">
                        <div class="grafico-dona-interior"><strong id="totalDona">0</strong><span>operaciones</span></div>
                    </div>
                    <div id="leyendaMotivos" class="leyenda-motivos"></div>
                </div>
            </article>
            <article class="grafico-card">
                <h3>Costo estimado por motivo</h3>
                <p>Impacto financiero calculado con el precio de compra actual.</p>
                <div id="barrasCostos" class="barras-costos"></div>
            </article>
            <article class="grafico-card ancho">
                <h3>Evolución de pérdidas</h3>
                <p>Costo diario estimado · últimas siete fechas con movimientos en los resultados.</p>
                <div id="graficoTemporal" class="grafico-temporal"></div>
            </article>
        </div>
        <div class="grafico-nota">Los gráficos usan los mismos registros del reporte y responden a los filtros y a la búsqueda. Los importes son estimados; no se suman cantidades físicas de productos diferentes en las gráficas.</div>
    </section>

    <section class="panel">
        <h2>➕ Registrar una merma</h2>
        <p class="subtexto">Indica el producto, el motivo y la cantidad perdida. El registro descontará existencias y quedará identificado en el historial de movimientos.</p>
        <% if (esAdministrador) { %>
        <form id="formularioMerma" action="<%= contexto %>/mermas" method="post">
            <input type="hidden" name="accion" value="registrar">
            <input type="hidden" name="csrfToken" value="<%= escapar(csrf) %>">
            <div class="form-grid">
                <div class="completo">
                    <label for="idProducto">Producto afectado *</label>
                    <select id="idProducto" name="idProducto" required>
                        <option value="">Selecciona un producto</option>
                        <% for (Producto p : productos) { if (p.isActivo()) { %>
                        <option value="<%= p.getIdProducto() %>"><%= escapar(p.getCodigo()) %> — <%= escapar(p.getDescripcion()) %> (Disponible: <%= numero(p.getCantidad(), 3) %>)</option>
                        <% } } %>
                    </select>
                </div>
                <div>
                    <label for="motivoRegistro">Motivo *</label>
                    <select id="motivoRegistro" name="motivo" required>
                        <option value="">Selecciona el motivo</option>
                        <option value="ROTURA">💔 Rotura</option>
                        <option value="VENCIMIENTO">⏳ Vencimiento</option>
                        <option value="DETERIORO">⚠️ Deterioro</option>
                        <option value="PERDIDA">📦 Pérdida</option>
                        <option value="OTRO">📝 Otro</option>
                    </select>
                </div>
                <div>
                    <label for="cantidad">Cantidad perdida *</label>
                    <input type="number" id="cantidad" name="cantidad" min="0.001" max="999999999.999" step="0.001" placeholder="Ej. 1.000" required>
                    <span class="ayuda">Debe ser mayor que cero y no superar las existencias disponibles.</span>
                </div>
                <div class="completo">
                    <label for="detalle">Detalle u observación</label>
                    <textarea id="detalle" name="detalle" maxlength="180" placeholder="Describe qué ocurrió..."></textarea>
                    <span class="ayuda">Máximo 180 caracteres. Obligatorio si seleccionas «Otro».</span>
                </div>
                <div class="completo acciones">
                    <button class="boton" type="submit">Registrar merma</button>
                    <a class="boton claro" href="<%= contexto %>/movimientos">Ver todos los movimientos</a>
                </div>
            </div>
        </form>
        <div class="nota">🔒 Solo el Administrador puede registrar mermas. El usuario responsable se obtiene de la sesión, nunca del formulario.</div>
        <% } else { %>
        <div class="nota">🔒 Tu cuenta tiene permisos de consulta. El registro de mermas está reservado a usuarios con el rol Administrador.</div>
        <% } %>
    </section>

    <section class="panel" id="reporte">
        <div class="panel-cabecera">
            <div>
                <h2>🔎 Reporte económico de mermas</h2>
                <p class="subtexto">Filtra los registros almacenados en SQL Server por fecha y motivo.</p>
            </div>
            <% if (filtrosAplicados) { %><span class="etiqueta-estado">Filtros aplicados</span><% } %>
        </div>
        <form action="<%= contexto %>/mermas" method="get">
            <div class="filtros-grid">
                <div><label for="fechaInicio">Fecha inicial</label><input type="date" id="fechaInicio" name="fechaInicio" value="<%= escapar(fechaInicio) %>"></div>
                <div><label for="fechaFin">Fecha final</label><input type="date" id="fechaFin" name="fechaFin" value="<%= escapar(fechaFin) %>"></div>
                <div><label for="motivoFiltro">Motivo</label>
                    <select id="motivoFiltro" name="motivo">
                        <option value="">Todos los motivos</option>
                        <% String[] motivos = {"ROTURA","VENCIMIENTO","DETERIORO","PERDIDA","OTRO"};
                           for (String motivo : motivos) { %>
                        <option value="<%= motivo %>" <%= motivo.equals(motivoFiltro) ? "selected" : "" %>><%= escapar(nombreMotivo(motivo)) %></option>
                        <% } %>
                    </select>
                </div>
                <div class="acciones" style="align-self:end;margin-top:0;">
                    <button class="boton" type="submit">🔎 Aplicar filtros</button>
                </div>
            </div>
            <div class="acciones">
                <a href="<%= contexto %>/mermas#reporte" class="boton claro">↻ Limpiar filtros</a>
                <button type="button" class="boton verde" id="exportarCsv">↓ Exportar CSV</button>
            </div>
        </form>
        <div class="busqueda">
            <label for="buscarResultados">Buscar en resultados</label>
            <input id="buscarResultados" type="search" placeholder="Producto, motivo, usuario o detalle...">
            <span class="resumen-busqueda" id="contadorFilas">Mostrando <%= reporte.size() %> de <%= reporte.size() %> registros</span>
        </div>

        <div class="tabla-scroll">
            <table id="tablaReporte">
                <thead><tr>
                    <th>ID</th><th>Fecha</th><th>Producto</th><th>Motivo</th>
                    <th>Cantidad</th><th>Antes</th><th>Después</th>
                    <th>Precio compra actual</th><th>Costo estimado</th><th>Usuario</th><th>Detalle</th>
                </tr></thead>
                <tbody>
                <% for (ReporteMerma m : reporte) {
                       String nombreUsuario = nombresUsuarios.get(m.getIdMovimiento());
                       if (nombreUsuario == null || nombreUsuario.isEmpty()) {
                           nombreUsuario = "Usuario #" + m.getIdUsuario();
                       }
                %>
                <tr class="fila-merma"
                    data-motivo="<%= escapar(m.getMotivo()) %>"
                    data-costo="<%= m.getCostoEstimadoActual() == null ? "0" : m.getCostoEstimadoActual().toPlainString() %>"
                    data-dia="<%= m.getFechaMovimiento() == null ? "" : m.getFechaMovimiento().toLocalDate().toString() %>">
                    <td><%= m.getIdMovimiento() %></td>
                    <td><%= m.getFechaMovimiento() == null ? "—" : escapar(m.getFechaMovimiento().format(fechaFormato)) %></td>
                    <td><span class="producto"><%= escapar(m.getNombreProducto()) %></span><span class="codigo"><%= escapar(m.getCodigo()) %></span></td>
                    <td><span class="pastilla"><%= escapar(nombreMotivo(m.getMotivo())) %></span></td>
                    <td class="perdida">-<%= numero(m.getCantidad(), 3) %></td>
                    <td><%= numero(m.getStockAnterior(), 3) %></td>
                    <td><strong><%= numero(m.getStockPosterior(), 3) %></strong></td>
                    <td>B/. <%= numero(m.getPrecioCompraActual(), 2) %></td>
                    <td class="dinero">B/. <%= numero(m.getCostoEstimadoActual(), 2) %></td>
                    <td><%= escapar(nombreUsuario) %></td>
                    <td><%= escapar(m.getDetalle()) %></td>
                </tr>
                <% } %>
                </tbody>
            </table>
        </div>
        <div class="vacio" id="sinResultados" style="<%= reporte.isEmpty() ? "" : "display:none;" %>">
            <strong>No se encontraron mermas</strong>
            Intenta cambiar los filtros o el término de búsqueda.
        </div>
        <div class="nota">💡 El costo de las pérdidas se estima con el precio de compra <strong>actual</strong> y puede variar si se actualiza ese precio. La búsqueda de texto filtra solo los resultados ya consultados; el CSV exporta las filas visibles.</div>
    </section>
</main>
<script>
(function () {
    'use strict';
    const form = document.getElementById('formularioMerma');
    const motivo = document.getElementById('motivoRegistro');
    const detalle = document.getElementById('detalle');
    if (motivo && detalle) {
        const actualizarObligatorio = () => { detalle.required = motivo.value === 'OTRO'; };
        motivo.addEventListener('change', actualizarObligatorio);
        actualizarObligatorio();
    }
    if (form) {
        form.addEventListener('submit', function (e) {
            if (!window.confirm('¿Confirmas el registro de esta merma? Se descontará la cantidad del inventario.')) {
                e.preventDefault();
            }
        });
    }
    const tabla = document.getElementById('tablaReporte');
    const buscar = document.getElementById('buscarResultados');
    const contador = document.getElementById('contadorFilas');
    const sinResultados = document.getElementById('sinResultados');
    const filas = Array.from(tabla.querySelectorAll('tbody tr.fila-merma'));

    function visibles() {
        return filas.filter(f => f.style.display !== 'none');
    }
    function actualizarBusqueda() {
        const texto = (buscar.value || '').trim().toLocaleLowerCase('es');
        filas.forEach(f => {
            f.style.display = f.textContent.toLocaleLowerCase('es').includes(texto) ? '' : 'none';
        });
        const cantidad = visibles().length;
        contador.textContent = 'Mostrando ' + cantidad + ' de ' + filas.length + ' registros';
        sinResultados.style.display = cantidad ? 'none' : '';
    }
    buscar.addEventListener('input', actualizarBusqueda);
    actualizarBusqueda();

    document.getElementById('exportarCsv').addEventListener('click', function () {
        const actuales = visibles();
        if (!actuales.length) {
            window.alert('No hay registros visibles para exportar.');
            return;
        }
        function escaparCsv(valor, numerico) {
            let v = (valor || '').replace(/\s+/g, ' ').trim();
            // La proteccion de formulas aplica a texto; los numeros negativos son seguros.
            if (!numerico && /^[=+@\-\t\r]/.test(v)) v = "'" + v;
            return '"' + v.replace(/"/g, '""') + '"';
        }
        const cabeceras = Array.from(tabla.querySelectorAll('thead th'))
            .map(c => escaparCsv(c.textContent, false));
        const datos = actuales.map(f => Array.from(f.cells)
            .map((c, i) => {
                let valor = c.textContent;
                if (i === 2) {
                    const nombre = c.querySelector('.producto');
                    const codigo = c.querySelector('.codigo');
                    valor = (nombre ? nombre.textContent.trim() : '')
                        + (codigo ? ' (' + codigo.textContent.trim() + ')' : '');
                }
                if (i === 7 || i === 8) valor = valor.replace('B/.', '').trim();
                return escaparCsv(valor, [0,4,5,6,7,8].includes(i));
            }).join(';'));
        const contenido = '\uFEFF' + [cabeceras.join(';'), ...datos].join('\r\n');
        const blob = new Blob([contenido], {type:'text/csv;charset=utf-8;'});
        const url = URL.createObjectURL(blob);
        const enlace = document.createElement('a');
        enlace.href = url;
        enlace.download = 'JavaSysWeb507_Reporte_Mermas.csv';
        document.body.appendChild(enlace);
        enlace.click();
        enlace.remove();
        URL.revokeObjectURL(url);
    });
}());
</script>
<script src="<%= contexto %>/js/graficos-mermas.js" defer></script>
</body>
</html>
