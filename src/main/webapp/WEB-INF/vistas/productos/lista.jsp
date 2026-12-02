<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.LinkedHashSet" %>
<%@ page import="java.util.Set" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.math.RoundingMode" %>
<%@ page import="com.sysventas.javasysweb_.model.Producto" %>

<%!
    private String escapar(String valor) {
        if (valor == null) return "";
        return valor.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
    private String decimal(BigDecimal numero) {
        return numero == null ? "0" : numero.toPlainString();
    }
    private String balboas(BigDecimal numero) {
        return numero == null ? "0.00" : numero.setScale(2, RoundingMode.HALF_UP).toPlainString();
    }
%>

<%
    @SuppressWarnings("unchecked")
    List<Producto> productos = (List<Producto>) request.getAttribute("productos");
    boolean esAdministrador = Boolean.TRUE.equals(request.getAttribute("esAdministrador"));
    int registrados = 0, activos = 0, inactivos = 0, stockBajo = 0;
    Set<String> categorias = new LinkedHashSet<>();
    if (productos != null) {
        for (Producto p : productos) {
            registrados++;
            if (p.isActivo()) {
                activos++;
                if (p.tieneStockBajo()) stockBajo++;
            } else {
                inactivos++;
            }
            if (p.getNombreCategoria() != null && !p.getNombreCategoria().isBlank()) {
                categorias.add(p.getNombreCategoria());
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Productos e inventario | JavaSysWeb 507</title>
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/modulos.css">
    <style>
        /* Complementos exclusivos del listado: no alteran los otros módulos. */
        .ix-page { font-family:Montserrat,Arial,sans-serif; color:#12345e; }
        .ix-title { display:flex; justify-content:space-between; align-items:center; gap:18px; flex-wrap:wrap; margin:8px 0 27px; }
        .ix-title h1 { margin:0 0 7px; font-size:clamp(25px,3vw,36px); letter-spacing:-.7px; }
        .ix-title p { margin:0; color:#6e84a0; font-size:14px; line-height:1.6; }
        .ix-kpis { display:grid; grid-template-columns:repeat(4,minmax(0,1fr)); gap:16px; margin-bottom:26px; }
        .ix-kpi,.ix-card { background:#fff; border:1px solid #dce7f5; border-radius:19px; box-shadow:0 6px 22px rgba(24,65,114,.04); }
        .ix-kpi { padding:22px; min-width:0; }
        .ix-kpi-icon { font-size:23px; margin-bottom:14px; }
        .ix-kpi-number { display:block; font-size:34px; font-weight:800; line-height:1.15; color:#0d376c; }
        .ix-kpi-label { display:block; font-size:12px; color:#59779c; margin-top:9px; font-weight:700; }
        .ix-card { padding:27px 30px; margin-bottom:26px; }
        .ix-card h2 { font-size:20px; margin:0 0 6px; color:#0b3164; }
        .ix-help { color:#7389a7; font-size:12px; margin:0 0 22px; }
        .ix-filters { display:grid; grid-template-columns:1.4fr 1fr 1fr 1fr; gap:16px; }
        .ix-field { display:flex; flex-direction:column; gap:9px; min-width:0; }
        .ix-field label { font-size:12px; font-weight:800; }
        .ix-field input,.ix-field select { width:100%; min-width:0; min-height:51px; box-sizing:border-box; padding:12px 14px; border:1.5px solid #cfe0f4; border-radius:11px; background:#fff; color:#173b6b; font:inherit; font-size:13px; }
        .ix-field input:focus,.ix-field select:focus { outline:none; border-color:#0875df; box-shadow:0 0 0 3px rgba(8,117,223,.1); }
        .ix-tools { display:flex; flex-wrap:wrap; align-items:center; justify-content:space-between; gap:15px; margin-top:22px; }
        .ix-counter { color:#58789c; font-size:12px; font-weight:700; }
        .ix-buttons { display:flex; flex-wrap:wrap; gap:10px; }
        .ix-btn { display:inline-flex; align-items:center; justify-content:center; gap:6px; cursor:pointer; padding:12px 17px; border-radius:10px; border:1px solid transparent; font:inherit; font-size:12px; font-weight:800; text-decoration:none; }
        .ix-btn-primary { background:#096bda; color:#fff; }
        .ix-btn-light { background:#eaf3ff; color:#075ab9; border-color:#d8e8ff; }
        .ix-btn-danger { background:#fff0f2; color:#be1640; border-color:#ffe5e9; }
        .ix-btn-green { background:#e9f9ee; color:#146b37; border-color:#cbeed6; }
        .ix-btn:hover { filter:brightness(.97); }
        .ix-table-wrap { overflow-x:auto; }
        .ix-table { border-collapse:collapse; width:100%; min-width:1200px; color:#17365d; }
        .ix-table th { padding:17px 12px; text-align:left; background:#eef5fd; font-size:12px; white-space:nowrap; }
        .ix-table td { padding:17px 12px; border-bottom:1px solid #e6edf6; font-size:12px; line-height:1.5; }
        .ix-table tbody tr:last-child td { border-bottom:0; }
        .ix-product { font-weight:800; }
        .ix-money { font-weight:700; white-space:nowrap; }
        .ix-actions { display:flex; align-items:center; gap:8px; white-space:nowrap; }
        .ix-actions form { margin:0; }
        .ix-chip { display:inline-block; padding:6px 11px; border-radius:999px; font-weight:800; font-size:11px; white-space:nowrap; }
        .ix-ok { background:#ddfbe9; color:#076834; }
        .ix-off { background:#eff2f7; color:#73839c; }
        .ix-alert { background:#fff2d7; color:#93600b; }
        .ix-empty { text-align:center; padding:35px !important; color:#7890ab; }
        .ix-note { color:#8094ae; font-size:11px; margin-top:17px; text-align:right; }
        .ix-notice { padding:14px 17px; border-radius:12px; margin:0 0 20px; font-size:13px; }
        .ix-success { background:#effcf3; border:1px solid #a0eeb6; color:#176537; }
        .ix-error { background:#fff1f1; border:1px solid #ffcccc; color:#982a30; }
        .ix-sr-only { position:absolute; width:1px; height:1px; padding:0; margin:-1px; overflow:hidden; clip:rect(0,0,0,0); white-space:nowrap; border:0; }
        @media(max-width:1050px) { .ix-filters { grid-template-columns:repeat(2,minmax(0,1fr)); } .ix-kpis { grid-template-columns:repeat(2,minmax(0,1fr)); } }
        @media(max-width:600px) { .ix-filters,.ix-kpis { grid-template-columns:1fr; } .ix-card { padding:20px 16px; } .ix-title .ix-btn { width:100%; } .ix-tools,.ix-buttons { align-items:stretch; flex-direction:column; } .ix-buttons .ix-btn { width:100%; } .ix-table th,.ix-table td { padding:13px 10px; } }
    </style>
    <!-- Tema común JavaSysWeb 507: morado y dorado -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tema507.css?v=507-final">
</head>
<body class="mv-page ix-page">
<header class="mv-header">
    <div class="mv-container mv-header-inner">
        <a class="mv-brand-home" href="${pageContext.request.contextPath}/inicio" aria-label="JavaSysWeb 507: volver al panel principal">
            <div class="mv-brand">🛒 JavaSys<span>Web</span></div>
            <span class="mv-tagline">🇵🇦 La mejor tienda de Panamá 507 🦥 🦜</span>
        </a>
        <a class="mv-link" href="${pageContext.request.contextPath}/inicio">← Volver al panel</a>
    </div>
</header>

<main class="mv-container mv-main">
    <div class="ix-title">
        <div>
            <h1>🛍️ Gestión de Productos</h1>
            <p>Consulta existencias, define mínimos y encuentra artículos que necesitan reposición.</p>
        </div>
        <% if (esAdministrador) { %>
            <a class="ix-btn ix-btn-primary" href="${pageContext.request.contextPath}/productos?accion=nuevo">+ Nuevo producto</a>
        <% } %>
    </div>

    <% if (request.getAttribute("mensaje") != null) { %>
        <div class="ix-notice ix-success" role="status"><%= escapar(String.valueOf(request.getAttribute("mensaje"))) %></div>
    <% } %>
    <% if (request.getAttribute("error") != null) { %>
        <div class="ix-notice ix-error" role="alert"><%= escapar(String.valueOf(request.getAttribute("error"))) %></div>
    <% } %>

    <div class="ix-kpis" aria-label="Resumen de productos">
        <div class="ix-kpi"><div class="ix-kpi-icon">📦</div><strong class="ix-kpi-number"><%= registrados %></strong><span class="ix-kpi-label">Productos registrados</span></div>
        <div class="ix-kpi"><div class="ix-kpi-icon">✅</div><strong class="ix-kpi-number"><%= activos %></strong><span class="ix-kpi-label">Productos activos</span></div>
        <div class="ix-kpi"><div class="ix-kpi-icon">⏸️</div><strong class="ix-kpi-number"><%= inactivos %></strong><span class="ix-kpi-label">Productos inactivos</span></div>
        <div class="ix-kpi"><div class="ix-kpi-icon">⚠️</div><strong class="ix-kpi-number"><%= stockBajo %></strong><span class="ix-kpi-label">Con stock bajo o agotado</span></div>
    </div>

    <section class="ix-card" aria-labelledby="ixBuscarTitulo">
        <h2 id="ixBuscarTitulo">🔎 Buscar y filtrar productos</h2>
        <p class="ix-help">Los filtros se aplican al instante, sin recargar la página.</p>
        <div class="ix-filters">
            <div class="ix-field">
                <label for="ixBuscar">Buscar producto</label>
                <input id="ixBuscar" type="search" placeholder="Nombre, código o categoría..." autocomplete="off">
            </div>
            <div class="ix-field">
                <label for="ixEstado">Estado / existencias</label>
                <select id="ixEstado">
                    <option value="todos">Todos los productos</option>
                    <option value="activo">Solo activos</option>
                    <option value="inactivo">Solo inactivos</option>
                    <option value="bajo">⚠️ Stock bajo (incluye agotados)</option>
                    <option value="agotado">Sin existencias</option>
                </select>
            </div>
            <div class="ix-field">
                <label for="ixCategoria">Categoría</label>
                <select id="ixCategoria">
                    <option value="todas">Todas las categorías</option>
                    <% for (String categoria : categorias) { %>
                        <option value="<%= escapar(categoria) %>"><%= escapar(categoria) %></option>
                    <% } %>
                </select>
            </div>
            <div class="ix-field">
                <label for="ixOrden">Ordenar por</label>
                <select id="ixOrden">
                    <option value="original">Orden original</option>
                    <option value="nombre-asc">Nombre A–Z</option>
                    <option value="nombre-desc">Nombre Z–A</option>
                    <option value="cantidad-desc">Mayor cantidad</option>
                    <option value="cantidad-asc">Menor cantidad</option>
                    <option value="precio-desc">Mayor precio de venta</option>
                    <option value="precio-asc">Menor precio de venta</option>
                </select>
            </div>
        </div>
        <div class="ix-tools">
            <span id="ixContador" class="ix-counter" aria-live="polite">Mostrando <%= registrados %> de <%= registrados %> productos</span>
            <div class="ix-buttons">
                <button id="ixLimpiar" class="ix-btn ix-btn-light" type="button">↻ Limpiar filtros</button>
                <button id="ixExportar" class="ix-btn ix-btn-green" type="button">📤 Exportar CSV</button>
            </div>
        </div>
    </section>

    <section class="ix-card" aria-label="Listado de productos">
        <div class="ix-table-wrap" tabindex="0" role="region" aria-label="Tabla de productos; desplazable horizontalmente">
            <table class="ix-table" id="ixTabla">
                <thead>
                    <tr>
                        <th>ID</th><th>Código</th><th>Producto</th><th>Categoría</th>
                        <th>Precio compra</th><th>Precio venta</th><th>Cantidad</th>
                        <th>Stock mínimo</th><th>Alerta</th><th>Estado</th>
                        <% if (esAdministrador) { %><th>Acciones</th><% } %>
                    </tr>
                </thead>
                <tbody id="ixCuerpo">
                    <% if (productos != null) {
                        for (Producto p : productos) {
                            BigDecimal cantidad = p.getCantidad() == null ? BigDecimal.ZERO : p.getCantidad();
                            BigDecimal minimo = p.getStockMinimo() == null ? BigDecimal.TEN : p.getStockMinimo();
                            boolean agotado = p.isActivo() && cantidad.compareTo(BigDecimal.ZERO) == 0;
                            boolean bajo = p.isActivo() && cantidad.compareTo(minimo) <= 0;
                            String alerta = !p.isActivo() ? "inactivo" : agotado ? "agotado" : bajo ? "bajo" : "normal";
                    %>
                    <tr class="ix-producto-fila"
                        data-id="<%= p.getIdProducto() %>"
                        data-codigo="<%= escapar(p.getCodigo()) %>"
                        data-nombre="<%= escapar(p.getDescripcion()) %>"
                        data-categoria="<%= escapar(p.getNombreCategoria()) %>"
                        data-estado="<%= p.isActivo() ? "activo" : "inactivo" %>"
                        data-alerta="<%= alerta %>"
                        data-compra="<%= decimal(p.getPrecioCompra()) %>"
                        data-venta="<%= decimal(p.getPrecioVenta()) %>"
                        data-cantidad="<%= decimal(cantidad) %>"
                        data-minimo="<%= decimal(minimo) %>">
                        <td><%= p.getIdProducto() %></td>
                        <td><%= escapar(p.getCodigo()) %></td>
                        <td class="ix-product"><%= escapar(p.getDescripcion()) %></td>
                        <td><%= escapar(p.getNombreCategoria()) %></td>
                        <td>B/. <%= balboas(p.getPrecioCompra()) %></td>
                        <td class="ix-money">B/. <%= balboas(p.getPrecioVenta()) %></td>
                        <td><strong><%= decimal(cantidad) %></strong></td>
                        <td><%= decimal(minimo) %></td>
                        <td>
                            <% if (!p.isActivo()) { %>
                                <span class="ix-chip ix-off">No aplica</span>
                            <% } else if (agotado) { %>
                                <span class="ix-chip ix-alert">Agotado</span>
                            <% } else if (bajo) { %>
                                <span class="ix-chip ix-alert">⚠️ Stock bajo</span>
                            <% } else { %>
                                <span class="ix-chip ix-ok">Normal</span>
                            <% } %>
                        </td>
                        <td><span class="ix-chip <%= p.isActivo() ? "ix-ok" : "ix-off" %>"><%= p.isActivo() ? "Activo" : "Inactivo" %></span></td>
                        <% if (esAdministrador) { %>
                            <td>
                                <div class="ix-actions">
                                    <a class="ix-btn ix-btn-light" href="${pageContext.request.contextPath}/productos?accion=editar&amp;id=<%= p.getIdProducto() %>">Editar</a>
                                    <% if (p.isActivo()) { %>
                                        <form method="post" action="${pageContext.request.contextPath}/productos"
                                              onsubmit="return confirm('¿Seguro que deseas desactivar este producto?');">
                                            <input type="hidden" name="accion" value="desactivar">
                                            <input type="hidden" name="idProducto" value="<%= p.getIdProducto() %>">
                                            <input type="hidden" name="csrfToken" value="${sessionScope.csrfProductos}">
                                            <button class="ix-btn ix-btn-danger" type="submit">Desactivar</button>
                                        </form>
                                    <% } else { %>
                                        <form method="post" action="${pageContext.request.contextPath}/productos"
                                              onsubmit="return confirm('¿Deseas reactivar este producto?');">
                                            <input type="hidden" name="accion" value="reactivar">
                                            <input type="hidden" name="idProducto" value="<%= p.getIdProducto() %>">
                                            <input type="hidden" name="csrfToken" value="${sessionScope.csrfProductos}">
                                            <button class="ix-btn ix-btn-green" type="submit">Reactivar</button>
                                        </form>
                                    <% } %>
                                </div>
                            </td>
                        <% } %>
                    </tr>
                    <%  }
                       } %>
                    <tr id="ixSinResultados" hidden>
                        <td class="ix-empty" colspan="<%= esAdministrador ? 11 : 10 %>">No se encontraron productos con esos filtros.</td>
                    </tr>
                </tbody>
            </table>
        </div>
        <p class="ix-note">En celulares, desliza la tabla horizontalmente para ver todas las columnas.</p>
    </section>
</main>
<footer class="mv-footer">© 2026 JavaSysWeb | Gestión de inventario 🇵🇦 🦜</footer>

<script>
(function () {
    'use strict';
    var buscar = document.getElementById('ixBuscar');
    var estado = document.getElementById('ixEstado');
    var categoria = document.getElementById('ixCategoria');
    var orden = document.getElementById('ixOrden');
    var contador = document.getElementById('ixContador');
    var cuerpo = document.getElementById('ixCuerpo');
    var vacio = document.getElementById('ixSinResultados');
    var filas = Array.from(cuerpo.querySelectorAll('.ix-producto-fila'));
    var colador = new Intl.Collator('es', { sensitivity: 'base', numeric: true });
    var visibles = [];

    function normalizar(texto) {
        return String(texto || '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().trim();
    }

    function coincide(fila) {
        var d = fila.dataset;
        var palabra = normalizar(buscar.value);
        var texto = normalizar(d.codigo + ' ' + d.nombre + ' ' + d.categoria);
        var cumpleBusqueda = !palabra || texto.includes(palabra);
        var cumpleCategoria = categoria.value === 'todas' || d.categoria === categoria.value;
        var cumpleEstado = estado.value === 'todos'
            || (estado.value === 'bajo' && (d.alerta === 'bajo' || d.alerta === 'agotado'))
            || (estado.value === 'agotado' && d.alerta === 'agotado')
            || d.estado === estado.value;
        return cumpleBusqueda && cumpleCategoria && cumpleEstado;
    }

    function comparar(a, b) {
        var x = a.dataset, y = b.dataset;
        switch (orden.value) {
            case 'nombre-asc': return colador.compare(x.nombre, y.nombre);
            case 'nombre-desc': return colador.compare(y.nombre, x.nombre);
            case 'cantidad-desc': return Number(y.cantidad) - Number(x.cantidad);
            case 'cantidad-asc': return Number(x.cantidad) - Number(y.cantidad);
            case 'precio-desc': return Number(y.venta) - Number(x.venta);
            case 'precio-asc': return Number(x.venta) - Number(y.venta);
            default: return Number(x.id) - Number(y.id);
        }
    }

    function actualizar() {
        var ordenadas = filas.slice().sort(comparar);
        visibles = [];
        ordenadas.forEach(function (fila) {
            cuerpo.insertBefore(fila, vacio);
            var mostrar = coincide(fila);
            fila.hidden = !mostrar;
            fila.style.display = mostrar ? '' : 'none';
            if (mostrar) visibles.push(fila);
        });
        vacio.hidden = visibles.length !== 0;
        vacio.style.display = visibles.length ? 'none' : '';
        contador.textContent = 'Mostrando ' + visibles.length + ' de ' + filas.length + ' productos';
    }

    buscar.addEventListener('input', actualizar);
    estado.addEventListener('change', actualizar);
    categoria.addEventListener('change', actualizar);
    orden.addEventListener('change', actualizar);
    document.getElementById('ixLimpiar').addEventListener('click', function () {
        buscar.value = '';
        estado.value = 'todos';
        categoria.value = 'todas';
        orden.value = 'original';
        actualizar();
        buscar.focus();
    });

    function celdaCSV(valor) {
        var texto = String(valor == null ? '' : valor);
        // Reduce el riesgo de fórmulas en programas de hojas de cálculo.
        if (/^[\s]*[=+@\-]/.test(texto)) texto = "'" + texto;
        return '"' + texto.replace(/"/g, '""') + '"';
    }

    document.getElementById('ixExportar').addEventListener('click', function () {
        if (!visibles.length) {
            alert('No hay productos para exportar con los filtros actuales.');
            return;
        }
        var datos = [['ID','Codigo','Producto','Categoria','PrecioCompra','PrecioVenta','Cantidad','StockMinimo','Alerta','Estado']];
        visibles.forEach(function (fila) {
            var d = fila.dataset;
            datos.push([d.id,d.codigo,d.nombre,d.categoria,d.compra,d.venta,d.cantidad,d.minimo,d.alerta,d.estado]);
        });
        var csv = '\uFEFF' + datos.map(function (linea) { return linea.map(celdaCSV).join(';'); }).join('\r\n');
        var objeto = new Blob([csv], {type:'text/csv;charset=utf-8;'});
        var url = URL.createObjectURL(objeto);
        var enlace = document.createElement('a');
        enlace.href = url;
        enlace.download = 'JavaSysWeb_Productos_' + new Date().toISOString().slice(0,10) + '.csv';
        document.body.appendChild(enlace);
        enlace.click();
        enlace.remove();
        setTimeout(function () { URL.revokeObjectURL(url); }, 1000);
    });

    actualizar();
})();
</script>
</body>
</html>
