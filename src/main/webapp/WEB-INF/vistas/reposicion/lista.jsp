
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.util.Locale" %>
<%@ page import="com.sysventas.javasysweb_.model.ReposicionProducto" %>

<%!
    private String escapar(String valor) {
        if (valor == null) return "";
        return valor.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private String decimal(BigDecimal valor) {
        if (valor == null) return "0.000";
        return String.format(Locale.US, "%,.3f", valor);
    }

    private String dinero(BigDecimal valor) {
        if (valor == null) return "0.00";
        return String.format(Locale.US, "%,.2f", valor);
    }
%>

<%
    @SuppressWarnings("unchecked")
    List<ReposicionProducto> productos =
            (List<ReposicionProducto>)
                    request.getAttribute("productosReposicion");

    if (productos == null) {
        productos = Collections.emptyList();
    }

    Integer total = (Integer) request.getAttribute("totalProductos");
    Integer agotados = (Integer) request.getAttribute("productosAgotados");
    Integer bajos = (Integer) request.getAttribute("productosStockBajo");

    BigDecimal cantidadTotal =
            (BigDecimal) request.getAttribute("cantidadTotalReponer");

    BigDecimal costoTotal =
            (BigDecimal) request.getAttribute("costoTotalReposicion");

    String contexto = request.getContextPath();

    if (total == null) total = 0;
    if (agotados == null) agotados = 0;
    if (bajos == null) bajos = 0;
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Reposición Inteligente | JavaSysWeb 507</title>

    <style>
        :root {
            --azul: #0864da;
            --oscuro: #10376a;
            --fondo: #f0f5fd;
            --borde: #d8e6fa;
            --texto: #17375f;
            --suave: #627b9e;
            --verde: #137d50;
            --naranja: #a5640c;
        }

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            background: var(--fondo);
            color: var(--texto);
            font-family: Arial, Helvetica, sans-serif;
        }

        a {
            text-decoration: none;
        }

        .barra {
            background: #fff;
            border-bottom: 1px solid var(--borde);
            padding: 19px 5%;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 15px;
            flex-wrap: wrap;
        }

        .marca {
            color: var(--oscuro);
            font-size: 23px;
            font-weight: 800;
        }

        .marca span {
            color: var(--azul);
        }

        .navegacion {
            display: flex;
            flex-wrap: wrap;
            gap: 16px;
        }

        .navegacion a {
            color: var(--azul);
            font-size: 14px;
            font-weight: bold;
        }

        .contenedor {
            max-width: 1450px;
            margin: 0 auto;
            padding: 42px 25px 70px;
        }

        .etiqueta {
            color: var(--azul);
            text-transform: uppercase;
            font-weight: bold;
            font-size: 12px;
            letter-spacing: 2px;
        }

        h1 {
            color: var(--oscuro);
            font-size: clamp(30px, 4vw, 46px);
            margin: 15px 0 12px;
        }

        .descripcion {
            color: var(--suave);
            font-size: 17px;
            line-height: 1.6;
        }

        .tarjetas {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 20px;
            margin: 35px 0;
        }

        .tarjeta {
            background: #fff;
            border: 1px solid var(--borde);
            border-radius: 20px;
            padding: 25px;
            min-width: 0;
        }

        .icono {
            display: inline-flex;
            background: #eaf2ff;
            padding: 15px;
            font-size: 25px;
            border-radius: 15px;
            margin-bottom: 18px;
        }

        .numero {
            font-size: clamp(27px, 3vw, 38px);
            font-weight: 800;
            color: var(--oscuro);
            overflow-wrap: anywhere;
        }

        .tarjeta h3 {
            font-size: 15px;
            line-height: 1.4;
            margin: 12px 0 0;
        }

        .tarjeta p {
            color: var(--suave);
            font-size: 13px;
            line-height: 1.5;
        }

        .destacada {
            background: linear-gradient(125deg, #12386d, #0966d6);
            color: white;
            border: none;
        }

        .destacada .numero,
        .destacada p {
            color: white;
        }

        .panel {
            background: #fff;
            border: 1px solid var(--borde);
            border-radius: 22px;
            padding: 30px;
            margin-top: 25px;
        }

        .panel h2 {
            color: var(--oscuro);
            margin: 0 0 9px;
            font-size: 25px;
        }

        .subtitulo {
            color: var(--suave);
            line-height: 1.6;
            margin-bottom: 25px;
        }

        .acciones {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
            margin-bottom: 25px;
        }

        .boton {
            display: inline-block;
            border: 0;
            border-radius: 11px;
            padding: 13px 20px;
            font-weight: bold;
            cursor: pointer;
            font-size: 14px;
        }

        .principal {
            background: var(--azul);
            color: white;
        }

        .secundario {
            background: #edf4ff;
            color: var(--azul);
        }

        .verde {
            background: #e5f8ed;
            color: var(--verde);
        }

        .tabla-scroll {
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 1030px;
        }

        th {
            background: #edf4ff;
            color: var(--oscuro);
            text-align: left;
            padding: 20px 15px;
            font-size: 13px;
        }

        td {
            padding: 20px 15px;
            border-bottom: 1px solid #e3eaf4;
            font-size: 14px;
        }

        .producto {
            font-weight: bold;
            color: var(--oscuro);
        }

        .codigo {
            color: var(--suave);
            font-size: 12px;
            display: block;
            margin-top: 5px;
        }

        .cantidad {
            font-weight: bold;
            color: var(--oscuro);
        }

        .estado {
            display: inline-block;
            border-radius: 30px;
            padding: 8px 12px;
            font-size: 12px;
            font-weight: bold;
            white-space: nowrap;
        }

        .bajo {
            background: #fff0d4;
            color: var(--naranja);
        }

        .agotado {
            background: #ffe5e7;
            color: #b32636;
        }

        .nota {
            background: #eaf3ff;
            border: 1px solid #d6e6ff;
            border-radius: 14px;
            color: #345a8a;
            padding: 18px;
            margin-top: 23px;
            font-size: 14px;
            line-height: 1.6;
        }

        .vacio {
            text-align: center;
            padding: 50px 20px;
            color: var(--verde);
        }

        .vacio strong {
            display: block;
            margin: 15px 0;
            font-size: 22px;
        }

        @media (max-width: 1000px) {
            .tarjetas {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 600px) {
            .contenedor {
                padding: 25px 13px 50px;
            }

            .tarjetas {
                grid-template-columns: 1fr;
                gap: 12px;
            }

            .panel {
                padding: 20px 14px;
            }

            .barra {
                padding: 17px;
            }

            .acciones .boton {
                width: 100%;
                text-align: center;
            }
        }
    </style>
    <!-- Tema común JavaSysWeb 507: morado y dorado -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tema507.css?v=507-final">
</head>

<body class="reposicion-page">

<header class="barra">
    <a class="marca" href="<%= contexto %>/inicio" aria-label="JavaSysWeb 507: volver al panel principal">
        🛒 <span>JavaSys</span>Web 507
    </a>

    <nav class="navegacion">
        <a href="<%= contexto %>/inicio">Panel principal</a>
        <a href="<%= contexto %>/productos">Productos</a>
        <a href="<%= contexto %>/movimientos">Movimientos</a>
    </nav>
</header>

<main class="contenedor">

    <div class="etiqueta">
        Centro de Control 507 · SQL Server
    </div>

    <h1>📦 Reposición Inteligente</h1>

    <p class="descripcion">
        Consulta qué productos necesitan reponerse,
        cuánto se recomienda adquirir y cuál sería
        su costo estimado.
    </p>

    <!-- ======================================
         TARJETAS DE RESUMEN
         ====================================== -->

    <section class="tarjetas">

        <article class="tarjeta">
            <div class="icono">📋</div>
            <div class="numero"><%= total %></div>
            <h3>Productos por reponer</h3>
            <p>Artículos por debajo de su mínimo.</p>
        </article>

        <article class="tarjeta">
            <div class="icono">🚨</div>
            <div class="numero"><%= agotados %></div>
            <h3>Productos agotados</h3>
            <p>Artículos sin existencias disponibles.</p>
        </article>

        <article class="tarjeta">
            <div class="icono">⚠️</div>
            <div class="numero"><%= bajos %></div>
            <h3>Productos con stock bajo</h3>
            <p>Artículos que todavía tienen existencias.</p>
        </article>

        <article class="tarjeta destacada">
            <div class="icono">💰</div>
            <div class="numero">
                B/. <%= dinero(costoTotal) %>
            </div>
            <h3>Costo estimado de reposición</h3>
            <p>Calculado utilizando el precio de compra.</p>
        </article>

    </section>

    <!-- ======================================
         LISTA DE REPOSICIÓN
         ====================================== -->

    <section class="panel">

        <h2>📦 Lista de reposición recomendada</h2>

        <p class="subtitulo">
            Productos activos con existencias inferiores
            a su stock mínimo configurado.
        </p>

        <div class="acciones">
            <a class="boton principal"
               href="<%= contexto %>/movimientos">
                📥 Registrar entrada de mercancía
            </a>

            <a class="boton secundario"
               href="<%= contexto %>/reposicion">
                ↻ Actualizar recomendaciones
            </a>

            <button type="button"
                    class="boton verde"
                    onclick="exportarCSV()">
                ↓ Exportar CSV
            </button>
        </div>

        <% if (productos.isEmpty()) { %>

            <div class="vacio">
                <div style="font-size:45px;">✅</div>
                <strong>¡Inventario al día!</strong>
                No hay productos por debajo
                de su stock mínimo.
            </div>

        <% } else { %>

            <div class="tabla-scroll">
                <table id="tablaReposicion">
                    <thead>
                    <tr>
                        <th>Código</th>
                        <th>Producto</th>
                        <th>Categoría</th>
                        <th>Disponible</th>
                        <th>Stock mínimo</th>
                        <th>Reponer</th>
                        <th>Precio compra</th>
                        <th>Costo estimado</th>
                        <th>Estado</th>
                    </tr>
                    </thead>

                    <tbody>

                    <% for (ReposicionProducto p : productos) { %>

                        <tr>
                            <td>
                                <%= escapar(p.getCodigo()) %>
                            </td>

                            <td>
                                <span class="producto">
                                    <%= escapar(p.getDescripcion()) %>
                                </span>
                            </td>

                            <td>
                                <%= escapar(p.getNombreCategoria()) %>
                            </td>

                            <td>
                                <%= decimal(p.getCantidad()) %>
                            </td>

                            <td>
                                <%= decimal(p.getStockMinimo()) %>
                            </td>

                            <td class="cantidad">
                                <%= decimal(p.getCantidadReponer()) %>
                            </td>

                            <td>
                                B/. <%= dinero(p.getPrecioCompra()) %>
                            </td>

                            <td class="cantidad">
                                B/. <%= dinero(p.getCostoReposicion()) %>
                            </td>

                            <td>
                                <% if (p.isAgotado()) { %>
                                    <span class="estado agotado">
                                        Agotado
                                    </span>
                                <% } else { %>
                                    <span class="estado bajo">
                                        Stock bajo
                                    </span>
                                <% } %>
                            </td>
                        </tr>

                    <% } %>

                    </tbody>
                </table>
            </div>

        <% } %>

        <div class="nota">
            💡 <strong>Importante:</strong>
            las recomendaciones no modifican las existencias.
            Cuando recibas mercancía, registra una entrada en
            el módulo de Movimientos de inventario.
            Así conservarás el historial de operaciones.
        </div>

        <p class="subtitulo" style="margin-top:20px;">
            Cantidad agregada sugerida:
            <strong><%= decimal(cantidadTotal) %></strong>.
            Este total combina cantidades de distintos productos,
            que podrían utilizar diferentes unidades de medida.
        </p>

    </section>

</main>

<script>
    function exportarCSV() {

        const tabla = document.getElementById("tablaReposicion");

        if (!tabla) {
            alert("No existen productos para exportar.");
            return;
        }

        const filas = [...tabla.querySelectorAll("tr")];

        function protegerCSV(valor) {
            let texto = valor.trim();

            // Evita que Excel interprete valores
            // como fórmulas al abrir el CSV.
            if (/^[=+\-@\t\r]/.test(texto)) {
                texto = "'" + texto;
            }

            return '"' + texto.replace(/"/g, '""') + '"';
        }

        const lineas = filas.map(fila => {
            const celdas = [...fila.querySelectorAll("th,td")];

            return celdas.map(celda =>
                protegerCSV(celda.textContent)
            ).join(";");
        });

        const contenido = "\uFEFF" + lineas.join("\r\n");

        const archivo = new Blob(
            [contenido],
            { type: "text/csv;charset=utf-8;" }
        );

        const enlace = document.createElement("a");
        enlace.href = URL.createObjectURL(archivo);
        enlace.download = "JavaSysWeb507_Reposicion.csv";

        document.body.appendChild(enlace);
        enlace.click();
        enlace.remove();

        URL.revokeObjectURL(enlace.href);
    }
</script>

</body>
</html>
