<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.math.RoundingMode" %>
<%@ page import="java.time.LocalDateTime" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="com.sysventas.javasysweb_.model.ReporteMovimientoProducto" %>

<%!
    private String rpEscapar(String dato) {
        if (dato == null) return "";
        return dato.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private String rpDecimal(BigDecimal valor) {
        if (valor == null) return "0.000";
        return valor.setScale(3, RoundingMode.HALF_UP).toPlainString();
    }
%>

<%
    @SuppressWarnings("unchecked")
    List<ReporteMovimientoProducto> reportesProducto =
            (List<ReporteMovimientoProducto>) request.getAttribute("reporteProductos");
    DateTimeFormatter rpFormatoFecha =
            DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
%>

<style>
    .rp-section { margin: 32px 0; font-family: Montserrat, Arial, sans-serif; }
    .rp-panel { background: #fff; border: 1px solid #d8e5f6; border-radius: 22px; padding: 30px; }
    .rp-header { display: flex; align-items: flex-start; justify-content: space-between; gap: 16px; flex-wrap: wrap; margin-bottom: 22px; }
    .rp-kicker { color: #0866d8; font-size: 11px; font-weight: 800; letter-spacing: 1.5px; margin-bottom: 9px; }
    .rp-header h2 { margin: 0 0 8px; color: #123867; font-size: clamp(21px, 2.3vw, 29px); font-weight: 800; }
    .rp-header p, .rp-note { color: #6982a3; font-size: 13px; line-height: 1.65; margin: 0; }
    .rp-pill { background: #eaf3ff; color: #0563d5; font-weight: 800; font-size: 12px; border-radius: 30px; padding: 10px 15px; white-space: nowrap; }
    .rp-scroll { overflow-x: auto; -webkit-overflow-scrolling: touch; }
    .rp-table { width: 100%; min-width: 1080px; border-collapse: collapse; color: #163a67; font-size: 13px; }
    .rp-table th { text-align: left; padding: 17px 13px; background: #edf4fd; font-size: 12px; font-weight: 800; white-space: nowrap; }
    .rp-table th:first-child { border-radius: 12px 0 0 0; }
    .rp-table th:last-child { border-radius: 0 12px 0 0; }
    .rp-table td { padding: 19px 13px; vertical-align: middle; border-bottom: 1px solid #e0eaf6; }
    .rp-product { display: block; font-weight: 800; }
    .rp-code { display: block; margin-top: 4px; color: #6c86a7; font-size: 11px; }
    .rp-strong { font-weight: 800; }
    .rp-positive { color: #087d4b; font-weight: 800; }
    .rp-negative { color: #ac5b1f; font-weight: 800; }
    .rp-neutral { color: #607796; font-weight: 800; }
    .rp-balance { white-space: nowrap; }
    .rp-plot { min-width: 150px; }
    .rp-plot-track { display: flex; height: 11px; background: #e8f0fa; border-radius: 20px; overflow: hidden; margin-bottom: 7px; }
    .rp-in { height: 100%; background: #1daa74; }
    .rp-out { height: 100%; background: #f3a04d; }
    .rp-plot-caption { color: #7187a5; font-size: 11px; white-space: nowrap; }
    .rp-dot-in, .rp-dot-out { display: inline-block; width: 8px; height: 8px; border-radius: 50%; margin-right: 4px; }
    .rp-dot-in { background: #1daa74; }
    .rp-dot-out { background: #f3a04d; margin-left: 10px; }
    .rp-footer { margin-top: 18px; display: flex; justify-content: space-between; gap: 12px; flex-wrap: wrap; }
    .rp-empty { padding: 34px 20px; text-align: center; color: #627c9e; background: #f8fbff; border: 1px dashed #cbddf2; border-radius: 14px; }
    @media (max-width: 640px) {
        .rp-panel { padding: 18px 14px; border-radius: 17px; }
        .rp-table td { padding: 15px 11px; }
        .rp-section { margin: 23px 0; }
    }
</style>

<section class="rp-section" aria-labelledby="rp-titulo-reporte">
    <div class="rp-panel">
        <div class="rp-header">
            <div>
                <div class="rp-kicker">REPORTE ESTADÍSTICO · SQL SERVER</div>
                <h2 id="rp-titulo-reporte">📦 Actividad por producto</h2>
                <p>Entradas, salidas y cantidades agrupadas por producto según los filtros del historial.</p>
            </div>
            <span class="rp-pill">
                <%= reportesProducto == null ? 0 : reportesProducto.size() %>
                productos con movimientos
            </span>
        </div>

        <% if (reportesProducto == null) { %>
            <div class="rp-empty" role="status">
                El reporte todavía no está disponible. Comprueba que el Servlet envía el atributo
                <strong>reporteProductos</strong>.
            </div>
        <% } else if (reportesProducto.isEmpty()) { %>
            <div class="rp-empty" role="status">
                No se encontraron movimientos para los filtros seleccionados.
            </div>
        <% } else { %>
            <div class="rp-scroll" tabindex="0" role="region"
                 aria-label="Tabla desplazable de actividad por producto">
                <table class="rp-table">
                    <thead>
                    <tr>
                        <th>Producto</th>
                        <th>Movimientos</th>
                        <th>Entradas</th>
                        <th>Salidas</th>
                        <th>Ingresado</th>
                        <th>Retirado</th>
                        <th>Balance de movimientos</th>
                        <th>Distribución</th>
                        <th>Último movimiento</th>
                    </tr>
                    </thead>
                    <tbody>
                    <% for (ReporteMovimientoProducto item : reportesProducto) {
                           int total = item.getTotalMovimientos();
                           double pctEntrada = total > 0
                                   ? Math.min(100.0, Math.max(0.0,
                                       item.getTotalEntradas() * 100.0 / total))
                                   : 0.0;
                           double pctSalida = total > 0
                                   ? Math.min(100.0, Math.max(0.0,
                                       item.getTotalSalidas() * 100.0 / total))
                                   : 0.0;
                           BigDecimal balance = item.getBalanceMovimientos();
                           LocalDateTime ultima = item.getUltimoMovimiento();
                    %>
                    <tr>
                        <td>
                            <span class="rp-product"><%= rpEscapar(item.getNombreProducto()) %></span>
                            <span class="rp-code"><%= rpEscapar(item.getCodigo()) %></span>
                        </td>
                        <td class="rp-strong"><%= total %></td>
                        <td><%= item.getTotalEntradas() %></td>
                        <td><%= item.getTotalSalidas() %></td>
                        <td><%= rpDecimal(item.getCantidadEntradas()) %></td>
                        <td><%= rpDecimal(item.getCantidadSalidas()) %></td>
                        <td class="rp-balance <%= balance.signum() > 0 ? "rp-positive" : (balance.signum() < 0 ? "rp-negative" : "rp-neutral") %>">
                            <%= balance.signum() > 0 ? "+" : "" %><%= rpDecimal(balance) %>
                        </td>
                        <td>
                            <div class="rp-plot"
                                 aria-label="<%= item.getTotalEntradas() %> entradas y <%= item.getTotalSalidas() %> salidas">
                                <div class="rp-plot-track" aria-hidden="true">
                                    <span class="rp-in" style="width: <%= pctEntrada %>%"></span>
                                    <span class="rp-out" style="width: <%= pctSalida %>%"></span>
                                </div>
                                <div class="rp-plot-caption">
                                    <span class="rp-dot-in"></span>Entradas
                                    <span class="rp-dot-out"></span>Salidas
                                </div>
                            </div>
                        </td>
                        <td><%= ultima == null ? "Sin fecha" : ultima.format(rpFormatoFecha) %></td>
                    </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        <% } %>

        <div class="rp-footer">
            <p class="rp-note">Las barras comparan el número de operaciones, no cantidades físicas.</p>
            <p class="rp-note">El balance corresponde a los movimientos filtrados; no representa el stock actual.</p>
        </div>
    </div>
</section>