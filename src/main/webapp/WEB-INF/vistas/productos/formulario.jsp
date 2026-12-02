<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="com.sysventas.javasysweb_.model.Producto" %>
<%@ page import="com.sysventas.javasysweb_.model.Categoria" %>

<%!
    private String escapar(String texto) {
        if (texto == null) return "";
        return texto.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }

    private String decimal(BigDecimal valor) {
        return valor == null ? "" : valor.toPlainString();
    }
%>

<%
    Producto producto = (Producto) request.getAttribute("producto");
    if (producto == null) {
        producto = new Producto(0, 0, "", "", "",
                BigDecimal.ZERO, BigDecimal.ZERO, BigDecimal.ZERO, true);
    }

    @SuppressWarnings("unchecked")
    List<Categoria> categorias =
            (List<Categoria>) request.getAttribute("categoriasActivas");

    boolean esEdicion = producto.getIdProducto() > 0;
    boolean hayCategorias = categorias != null && !categorias.isEmpty();
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= esEdicion ? "Editar" : "Registrar" %> producto | JavaSysWeb 507</title>

    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/modulos.css">

    <style>
        /* Estilos exclusivos de este formulario: no afectan otros módulos */
        .pf-wrap { max-width: 1120px; margin: 0 auto; }
        .pf-breadcrumb { margin: 0 0 20px; color: #7185a0; font-size: 12px; }
        .pf-breadcrumb a { text-decoration: none; color: #176aca; font-weight: 700; }
        .pf-heading { display: flex; align-items: center; justify-content: space-between; gap: 15px; margin-bottom: 24px; }
        .pf-heading h1 { margin: 0 0 8px; color: #13345e; font-size: clamp(24px, 3vw, 34px); letter-spacing: -.7px; }
        .pf-heading p { margin: 0; color: #6a7f99; font-size: 13px; line-height: 1.7; }
        .pf-mode { padding: 9px 13px; white-space: nowrap; border: 1px solid #cfe3ff; border-radius: 999px; background: #ecf5ff; color: #0c64c7; font-size: 11px; font-weight: 800; }
        .pf-layout { display: grid; grid-template-columns: minmax(0, 1.65fr) minmax(260px, .85fr); align-items: start; gap: 22px; }
        .pf-card { min-width: 0; padding: 30px; border: 1px solid #dfe8f4; border-radius: 20px; background: #fff; box-shadow: 0 8px 24px rgba(15, 55, 100, .045); }
        .pf-block + .pf-block { padding-top: 27px; margin-top: 27px; border-top: 1px solid #e6edf6; }
        .pf-block-heading { display: flex; gap: 13px; align-items: center; margin-bottom: 22px; }
        .pf-block-icon { width: 42px; height: 42px; flex: none; display: grid; place-items: center; border-radius: 12px; font-size: 20px; background: #eaf3ff; }
        .pf-block-heading h2 { margin: 0 0 3px; color: #13345e; font-size: 16px; font-weight: 800; }
        .pf-block-heading p { margin: 0; color: #8293a9; font-size: 11px; line-height: 1.5; }
        .pf-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 18px; }
        .pf-field { min-width: 0; margin-bottom: 18px; }
        .pf-grid .pf-field { margin-bottom: 0; }
        .pf-field label { display: block; margin-bottom: 9px; font-size: 12px; font-weight: 800; color: #17365d; }
        .pf-field input, .pf-field select { display: block; width: 100%; min-width: 0; min-height: 50px; padding: 12px 14px; border: 1.5px solid #d8e5f3; border-radius: 10px; background: #fff; color: #17365d; font: inherit; font-size: 13px; }
        .pf-field input:focus, .pf-field select:focus { outline: none; border-color: #0b72dc; box-shadow: 0 0 0 3px rgba(11,114,220,.12); }
        .pf-field input::placeholder { color: #9caec1; }
        .pf-help { margin-top: 7px; font-size: 10px; color: #8496aa; line-height: 1.6; }
        .pf-help-inline { display: flex; justify-content: space-between; gap: 8px; }
        .pf-notice { margin-bottom: 22px; padding: 14px 16px; border-radius: 11px; border: 1px solid #fecaca; background: #fff1f2; color: #991b1b; font-size: 12px; line-height: 1.7; }
        .pf-notice-info { border-color: #b8d8ff; background: #eef6ff; color: #194d81; }
        .pf-quick { display: flex; flex-wrap: wrap; align-items: center; gap: 12px; margin-top: 8px; }
        .pf-quick-note { color: #7689a1; font-size: 11px; line-height: 1.6; }
        .pf-actions { display: flex; flex-wrap: wrap; align-items: center; gap: 12px; margin-top: 28px; padding-top: 22px; border-top: 1px solid #e6edf6; }
        .pf-actions .mv-btn { min-height: 45px; display: inline-flex; align-items: center; justify-content: center; text-align: center; text-decoration: none; }
        .pf-actions button:disabled { opacity: .55; cursor: not-allowed; }
        .pf-side { display: grid; gap: 17px; }
        .pf-side .pf-card { padding: 24px; }
        .pf-side-title { margin: 0 0 6px; color: #13345e; font-size: 15px; font-weight: 800; }
        .pf-side-description { color: #6e829b; font-size: 11px; line-height: 1.8; margin: 0 0 20px; }
        .pf-metric { display: flex; justify-content: space-between; gap: 12px; align-items: baseline; padding: 13px 0; border-top: 1px solid #edf2f8; }
        .pf-metric span { font-size: 11px; color: #7186a0; }
        .pf-metric strong { color: #13345e; font-size: 16px; font-weight: 800; text-align: right; overflow-wrap: anywhere; }
        .pf-metric-big { padding: 15px; margin: 0 0 15px; background: linear-gradient(125deg,#103565,#096bd1); color: #fff; border-radius: 13px; }
        .pf-metric-big small { font-size: 11px; color: #e5f2ff; }
        .pf-metric-big strong { display: block; margin-top: 9px; font-size: 27px; overflow-wrap: anywhere; }
        .pf-warning { margin-top: 14px; padding: 12px 13px; border-radius: 9px; background: #fff7e8; border: 1px solid #ffe0a7; color: #925b10; font-size: 11px; line-height: 1.6; }
        .pf-warning[hidden], .pf-ok[hidden] { display: none; }
        .pf-ok { margin-top: 14px; padding: 12px 13px; border-radius: 9px; background: #effbf4; border: 1px solid #c8f0d4; color: #17613b; font-size: 11px; line-height: 1.6; }
        .pf-note { background: #f2f7ff; border: 1px solid #dce9fc; border-radius: 13px; padding: 18px; font-size: 11px; line-height: 1.8; color: #506f92; }
        .pf-note strong { display: block; margin-bottom: 7px; color: #17365d; font-size: 12px; }
        @media (max-width: 860px) { .pf-layout { grid-template-columns: 1fr; } .pf-side { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
        @media (max-width: 640px) { .pf-card { padding: 21px; border-radius: 15px; } .pf-grid, .pf-side { grid-template-columns: 1fr; } .pf-heading { align-items: flex-start; flex-direction: column; } .pf-block-heading { align-items: flex-start; } .pf-actions { flex-direction: column; align-items: stretch; } .pf-actions .mv-btn { width: 100%; } .pf-side .pf-card { padding: 20px; } }
        @media (prefers-reduced-motion: reduce) { .pf-card * { scroll-behavior: auto; } }
    </style>
    <!-- Tema común JavaSysWeb 507: morado y dorado -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tema507.css?v=507-final">
</head>

<body class="mv-page">
<header class="mv-header">
    <div class="mv-container mv-header-inner">
        <a class="mv-brand-home" href="${pageContext.request.contextPath}/inicio" aria-label="JavaSysWeb 507: volver al panel principal">
            <div class="mv-brand">🛒 JavaSys<span>Web</span></div>
            <span class="mv-tagline">🇵🇦 La mejor tienda de Panamá 507 🦥 🦜</span>
        </a>
        <a class="mv-link" href="${pageContext.request.contextPath}/productos">← Volver al listado</a>
    </div>
</header>

<main class="mv-container mv-main">
    <div class="pf-wrap">
        <div class="pf-breadcrumb">
            <a href="${pageContext.request.contextPath}/inicio">Inicio</a> /
            <a href="${pageContext.request.contextPath}/productos">Productos</a> /
            <%= esEdicion ? "Editar" : "Registrar" %>
        </div>

        <div class="pf-heading">
            <div>
                <h1><%= esEdicion ? "✏️ Editar producto" : "➕ Registrar producto" %></h1>
                <p><%= esEdicion ? "Actualiza los datos de este artículo sin perder su identificación." : "Completa los datos del nuevo artículo de tu inventario." %></p>
            </div>
            <span class="pf-mode"><%= esEdicion ? "MODO EDICIÓN" : "NUEVO REGISTRO" %></span>
        </div>

        <div class="pf-layout">
            <section class="pf-card" aria-label="Formulario de producto">
                <% if (request.getAttribute("error") != null) { %>
                    <div class="pf-notice" role="alert"><%= escapar(request.getAttribute("error").toString()) %></div>
                <% } %>
                <% if (!hayCategorias) { %>
                    <div class="pf-notice pf-notice-info" role="status">
                        No hay categorías activas disponibles. Registra o activa una categoría antes de guardar un producto.
                    </div>
                <% } %>

                <form id="formProducto" action="${pageContext.request.contextPath}/productos" method="post">
                    <input type="hidden" name="accion" value="guardar">
                    <input type="hidden" name="idProducto" value="<%= producto.getIdProducto() %>">
                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfProductos}">

                    <div class="pf-block">
                        <div class="pf-block-heading">
                            <div class="pf-block-icon" aria-hidden="true">📦</div>
                            <div><h2>Información general</h2><p>Identificación y clasificación del producto</p></div>
                        </div>

                        <div class="pf-field">
                            <label for="codigo">Código del producto *</label>
                            <input type="text" id="codigo" name="codigo" maxlength="40"
                                   placeholder="Ejemplo: PROD005" autocomplete="off"
                                   value="<%= escapar(producto.getCodigo()) %>" required>
                            <div class="pf-help pf-help-inline"><span>Identificador único del producto.</span><span id="codigoContador">0 / 40</span></div>
                        </div>

                        <div class="pf-field">
                            <label for="descripcion">Descripción del producto *</label>
                            <input type="text" id="descripcion" name="descripcion" maxlength="200"
                                   placeholder="Ejemplo: Cuaderno universitario"
                                   value="<%= escapar(producto.getDescripcion()) %>" required>
                            <div class="pf-help pf-help-inline"><span>Nombre que aparecerá en el inventario.</span><span id="descripcionContador">0 / 200</span></div>
                        </div>

                        <div class="pf-field">
                            <label for="idCategoria">Categoría *</label>
                            <select id="idCategoria" name="idCategoria" required>
                                <option value="">Selecciona una categoría</option>
                                <% if (categorias != null) {
                                    for (Categoria categoria : categorias) { %>
                                    <option value="<%= categoria.getIdCategoria() %>"
                                        <%= producto.getIdCategoria() == categoria.getIdCategoria() ? "selected" : "" %>>
                                        <%= escapar(categoria.getNombreCategoria()) %>
                                    </option>
                                <%  }
                                } %>
                            </select>
                            <div class="pf-help">Se muestran las categorías activas consultadas desde SQL Server.</div>
                        </div>
                    </div>

                    <div class="pf-block">
                        <div class="pf-block-heading">
                            <div class="pf-block-icon" aria-hidden="true">💰</div>
                            <div><h2>Precios y rentabilidad</h2><p>Estima los resultados sin modificar la base de datos</p></div>
                        </div>
                        <div class="pf-grid">
                            <div class="pf-field">
                                <label for="precioCompra">Precio de compra (B/.) *</label>
                                <input type="number" id="precioCompra" name="precioCompra" min="0" max="9999999999.99"
                                       step="0.01" inputmode="decimal" placeholder="0.00"
                                       value="<%= decimal(producto.getPrecioCompra()) %>" required>
                                <div class="pf-help">Costo unitario del artículo.</div>
                            </div>
                            <div class="pf-field">
                                <label for="precioVenta">Precio de venta (B/.) *</label>
                                <input type="number" id="precioVenta" name="precioVenta" min="0" max="9999999999.99"
                                       step="0.01" inputmode="decimal" placeholder="0.00"
                                       value="<%= decimal(producto.getPrecioVenta()) %>" required>
                                <div class="pf-help">Precio unitario al público.</div>
                            </div>
                        </div>
                    </div>

                    <div class="pf-block">
                        <div class="pf-block-heading">
                            <div class="pf-block-icon" aria-hidden="true">📊</div>
                            <div><h2>Existencias</h2><p>Cantidad disponible y estado del inventario</p></div>
                        </div>
                        <div class="pf-grid">
                            <div class="pf-field">
                                <label for="cantidad">Cantidad disponible *</label>
                                <input type="number" id="cantidad" name="cantidad" min="0" max="999999999.999"
                                       step="0.001" inputmode="decimal" placeholder="0.000"
                                       value="<%= decimal(producto.getCantidad()) %>" required>
                                <div class="pf-help">Existencias actuales. Hasta tres decimales y sin valores negativos.</div>
                            </div>
                            <div class="pf-field">
                                <label for="stockMinimo">Stock mínimo *</label>
                                <input type="number" id="stockMinimo" name="stockMinimo" min="0" max="999999999.999"
                                       step="0.001" inputmode="decimal" placeholder="Ejemplo: 10.000"
                                       value="<%= decimal(producto.getStockMinimo()) %>" required>
                                <div class="pf-help">Cuando la cantidad sea menor o igual a este valor, aparecerá una alerta.</div>
                            </div>
                        </div>
                        <% if (esEdicion) { %>
                            <div class="pf-quick">
                                <span class="pf-quick-note">Estado actual:</span>
                                <span class="mv-badge <%= producto.isActivo() ? "mv-active" : "mv-inactive" %>">
                                    <%= producto.isActivo() ? "Activo" : "Inactivo" %>
                                </span>
                                <span class="pf-quick-note">El estado se administra desde el listado de productos.</span>
                            </div>
                        <% } %>
                    </div>

                    <div class="pf-actions">
                        <button class="mv-btn mv-btn-primary" type="submit" <%= hayCategorias ? "" : "disabled" %>>
                            <%= esEdicion ? "💾 Guardar cambios" : "➕ Registrar producto" %>
                        </button>
                        <a class="mv-btn mv-btn-light" href="${pageContext.request.contextPath}/productos">Cancelar</a>
                    </div>
                </form>
            </section>

            <aside class="pf-side" aria-label="Información de apoyo">
                <div class="pf-card">
                    <h2 class="pf-side-title">📈 Cálculo de rentabilidad</h2>
                    <p class="pf-side-description">Se actualiza automáticamente al cambiar los precios. Es solo una vista previa.</p>
                    <div class="pf-metric-big">
                        <small>Ganancia bruta por unidad</small>
                        <strong id="gananciaUnidad" aria-live="polite">B/. 0.00</strong>
                    </div>
                    <div class="pf-metric"><span>Margen sobre venta</span><strong id="margenVenta">—</strong></div>
                    <div class="pf-metric"><span>Valor total al costo</span><strong id="valorCosto">B/. 0.00</strong></div>
                    <div class="pf-metric"><span>Venta potencial del stock</span><strong id="valorVenta">B/. 0.00</strong></div>
                    <div class="pf-warning" id="avisoPrecio" hidden>⚠️ El precio de venta es menor que el costo: existe una pérdida por unidad.</div>
                </div>
                <div class="pf-card">
                    <h2 class="pf-side-title">🔔 Estado de existencias</h2>
                    <p class="pf-side-description">Aviso calculado con el stock mínimo configurado para este producto.</p>
                    <div class="pf-ok" id="estadoExistencia">Introduce una cantidad para comprobar el inventario.</div>
                    <div class="pf-warning" id="avisoExistencia" hidden></div>
                </div>
                <div class="pf-note">
                    <strong>🔒 Datos protegidos</strong>
                    El formulario conserva la ruta del Servlet, los nombres de los campos y el token CSRF existentes.
                    Las vistas previas se calculan en el navegador. Al guardar, el mínimo se envía al Servlet y se almacena en SQL Server.
                </div>
            </aside>
        </div>
    </div>
</main>

<footer class="mv-footer">© 2026 JavaSysWeb | La mejor tienda de Panamá 507 🇵🇦</footer>

<script>
(function () {
    "use strict";

    const codigo = document.getElementById("codigo");
    const descripcion = document.getElementById("descripcion");
    const compra = document.getElementById("precioCompra");
    const venta = document.getElementById("precioVenta");
    const cantidad = document.getElementById("cantidad");
    const stockMinimo = document.getElementById("stockMinimo");
    const formato = new Intl.NumberFormat("es-PA", { minimumFractionDigits: 2, maximumFractionDigits: 2 });

    function valor(input) {
        if (!input.value.trim()) return null;
        const n = Number(input.value);
        return Number.isFinite(n) && n >= 0 ? n : null;
    }
    function dinero(n) {
        return n === null || !Number.isFinite(n) ? "—" : "B/. " + formato.format(n);
    }
    function actualizarContadores() {
        document.getElementById("codigoContador").textContent = codigo.value.length + " / 40";
        document.getElementById("descripcionContador").textContent = descripcion.value.length + " / 200";
    }
    function actualizarResumen() {
        const c = valor(compra);
        const v = valor(venta);
        const q = valor(cantidad);
        const minimo = valor(stockMinimo);
        const validos = c !== null && v !== null;
        const ganancia = validos ? v - c : null;
        const margen = validos && v > 0 ? (ganancia / v) * 100 : null;

        document.getElementById("gananciaUnidad").textContent = dinero(ganancia);
        document.getElementById("margenVenta").textContent = margen === null ? "—" : formato.format(margen) + " %";
        document.getElementById("valorCosto").textContent = dinero(c !== null && q !== null ? c * q : null);
        document.getElementById("valorVenta").textContent = dinero(v !== null && q !== null ? v * q : null);
        document.getElementById("avisoPrecio").hidden = !(validos && v < c);

        const normal = document.getElementById("estadoExistencia");
        const alerta = document.getElementById("avisoExistencia");
        if (q === null || minimo === null) {
            normal.hidden = false;
            normal.textContent = "Introduce una cantidad y un stock mínimo válidos para comprobar las existencias.";
            alerta.hidden = true;
        } else if (q === 0) {
            normal.hidden = true;
            alerta.hidden = false;
            alerta.textContent = "⛔ Sin existencias: la cantidad es cero.";
        } else if (q <= minimo) {
            normal.hidden = true;
            alerta.hidden = false;
            alerta.textContent = "⚠️ Stock bajo: " + q + " disponibles; mínimo configurado: " + minimo + ".";
        } else {
            normal.hidden = false;
            normal.textContent = "✅ Existencias normales: " + q + " disponibles; mínimo: " + minimo + ".";
            alerta.hidden = true;
        }
    }

    [compra, venta, cantidad, stockMinimo].forEach(input => input.addEventListener("input", actualizarResumen));
    [codigo, descripcion].forEach(input => input.addEventListener("input", actualizarContadores));
    actualizarContadores();
    actualizarResumen();
})();
</script>
</body>
</html>
