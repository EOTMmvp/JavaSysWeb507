<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sysventas.javasysweb_.model.ResumenMovimientos" %>
<%@ page import="java.time.format.DateTimeFormatter" %>

<%
    ResumenMovimientos estadisticas =
            (ResumenMovimientos) request.getAttribute("resumenMovimientos");

    int total = estadisticas == null ? 0 : estadisticas.getTotalMovimientos();
    int entradas = estadisticas == null ? 0 : estadisticas.getTotalEntradas();
    int salidas = estadisticas == null ? 0 : estadisticas.getTotalSalidas();
    int afectados = estadisticas == null ? 0 : estadisticas.getProductosAfectados();

    // La distribución se calcula por número de operaciones, no por unidades de stock.
    int operacionesClasificadas = entradas + salidas;
    int porcentajeEntradas = operacionesClasificadas == 0
            ? 0 : (int) Math.round(entradas * 100.0 / operacionesClasificadas);
    int porcentajeSalidas = operacionesClasificadas == 0
            ? 0 : 100 - porcentajeEntradas;

    String ultimaFecha = "Sin movimientos";
    if (estadisticas != null && estadisticas.getUltimoMovimiento() != null) {
        ultimaFecha = estadisticas.getUltimoMovimiento()
                .format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
    }
%>

<style>
    .rm-stats-section {
        margin: 30px 0;
        font-family: Montserrat, Arial, sans-serif;
    }
    .rm-stats-heading {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 16px;
        flex-wrap: wrap;
        margin-bottom: 20px;
    }
    .rm-stats-label {
        margin: 0 0 10px;
        color: #0664d9;
        font-size: 11px;
        font-weight: 800;
        letter-spacing: 1.5px;
        text-transform: uppercase;
    }
    .rm-stats-heading h2 {
        margin: 0 0 8px;
        color: #103767;
        font-size: clamp(22px, 3vw, 28px);
    }
    .rm-stats-heading p {
        margin: 0;
        color: #6d83a3;
        font-size: 14px;
        line-height: 1.55;
    }
    .rm-stats-grid {
        display: grid;
        grid-template-columns: repeat(4, minmax(0, 1fr));
        gap: 18px;
    }
    .rm-stat-card {
        min-width: 0;
        padding: 24px;
        background: #fff;
        border: 1px solid #d8e5f6;
        border-radius: 20px;
    }
    .rm-stat-icon {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        width: 52px;
        height: 52px;
        margin-bottom: 16px;
        border-radius: 15px;
        background: #eaf3ff;
        font-size: 25px;
    }
    .rm-stat-green .rm-stat-icon { background: #e4f8ec; }
    .rm-stat-orange .rm-stat-icon { background: #fff0dc; }
    .rm-stat-card strong {
        display: block;
        margin: 0 0 8px;
        color: #103767;
        font-size: 38px;
        font-weight: 800;
        line-height: 1.15;
    }
    .rm-stat-card h3 {
        margin: 0 0 7px;
        color: #103767;
        font-size: 15px;
        font-weight: 800;
    }
    .rm-stat-card p {
        margin: 0;
        color: #6d83a3;
        font-size: 12px;
        line-height: 1.5;
    }
    .rm-stats-footer {
        margin-top: 16px;
        padding: 15px 20px;
        background: #f8fbff;
        border: 1px solid #d8e5f6;
        border-radius: 14px;
        color: #547091;
        font-size: 13px;
    }
    .rm-stats-footer strong { color: #103767; }

    /* Gráfico: usa los valores calculados por SQL Server. */
    .rm-chart-card {
        display: grid;
        grid-template-columns: 180px minmax(0, 1fr);
        align-items: center;
        gap: 28px;
        margin-top: 18px;
        padding: 26px;
        background: #fff;
        border: 1px solid #d8e5f6;
        border-radius: 20px;
    }
    .rm-chart-ring {
        width: 170px;
        height: 170px;
        border-radius: 50%;
        display: grid;
        place-items: center;
        flex-shrink: 0;
    }
    .rm-chart-center {
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        width: 112px;
        height: 112px;
        background: #fff;
        border-radius: 50%;
        color: #103767;
    }
    .rm-chart-center strong { font-size: 32px; line-height: 1.2; }
    .rm-chart-center span { font-size: 12px; color: #6d83a3; }
    .rm-chart-title {
        margin: 0 0 6px;
        color: #103767;
        font-size: 21px;
        font-weight: 800;
    }
    .rm-chart-explanation {
        margin: 0 0 22px;
        color: #6d83a3;
        font-size: 13px;
        line-height: 1.6;
    }
    .rm-chart-row { margin: 0 0 18px; }
    .rm-chart-row:last-of-type { margin-bottom: 0; }
    .rm-chart-meta {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 12px;
        margin-bottom: 8px;
        color: #103767;
        font-size: 13px;
        font-weight: 700;
    }
    .rm-chart-track {
        overflow: hidden;
        height: 13px;
        border-radius: 999px;
        background: #edf3fa;
    }
    .rm-chart-fill {
        height: 100%;
        border-radius: 999px;
        transition: width .25s ease;
    }
    .rm-chart-entry { background: #20aa70; }
    .rm-chart-exit { background: #f3a14c; }
    .rm-chart-note {
        margin: 15px 0 0;
        color: #7388a4;
        font-size: 12px;
        line-height: 1.6;
    }
    @media (max-width: 1050px) {
        .rm-stats-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
    }
    @media (max-width: 650px) {
        .rm-stats-grid { grid-template-columns: 1fr; }
        .rm-stat-card { padding: 18px; }
        .rm-chart-card { grid-template-columns: 1fr; gap: 18px; padding: 20px; }
        .rm-chart-ring { margin: auto; }
        .rm-chart-title { font-size: 18px; }
    }
    @media (prefers-reduced-motion: reduce) {
        .rm-chart-fill { transition: none; }
    }
</style>

<section class="rm-stats-section" aria-labelledby="titulo-resumen-movimientos">
    <div class="rm-stats-heading">
        <div>
            <div class="rm-stats-label">INFORMACIÓN DE SQL SERVER</div>
            <h2 id="titulo-resumen-movimientos">📊 Resumen de movimientos</h2>
            <p>Estadísticas calculadas según los filtros aplicados.</p>
        </div>
    </div>

    <% if (estadisticas != null) { %>
        <div class="rm-stats-grid">
            <article class="rm-stat-card">
                <span class="rm-stat-icon" aria-hidden="true">📋</span>
                <strong><%= total %></strong>
                <h3>Movimientos registrados</h3>
                <p>Operaciones encontradas en SQL Server.</p>
            </article>

            <article class="rm-stat-card rm-stat-green">
                <span class="rm-stat-icon" aria-hidden="true">📥</span>
                <strong><%= entradas %></strong>
                <h3>Entradas</h3>
                <p>Operaciones que aumentaron las existencias.</p>
            </article>

            <article class="rm-stat-card rm-stat-orange">
                <span class="rm-stat-icon" aria-hidden="true">📤</span>
                <strong><%= salidas %></strong>
                <h3>Salidas</h3>
                <p>Operaciones que disminuyeron las existencias.</p>
            </article>

            <article class="rm-stat-card">
                <span class="rm-stat-icon" aria-hidden="true">📦</span>
                <strong><%= afectados %></strong>
                <h3>Productos afectados</h3>
                <p>Productos distintos con movimientos.</p>
            </article>
        </div>

        <div class="rm-stats-footer">
            🕒 <strong>Último movimiento:</strong> <%= ultimaFecha %>
        </div>

        <div class="rm-chart-card" aria-labelledby="rm-chart-title">
            <div class="rm-chart-ring"
                 role="img"
                 aria-label="Distribución de operaciones: <%= porcentajeEntradas %> por ciento entradas y <%= porcentajeSalidas %> por ciento salidas"
                 style="background: <%= operacionesClasificadas == 0
                     ? "#edf3fa"
                     : "conic-gradient(#20aa70 0% " + porcentajeEntradas
                     + "%, #f3a14c " + porcentajeEntradas + "% 100%)" %>;">
                <div class="rm-chart-center">
                    <strong><%= operacionesClasificadas %></strong>
                    <span>operaciones</span>
                </div>
            </div>

            <div>
                <h3 class="rm-chart-title" id="rm-chart-title">Distribución de movimientos</h3>
                <p class="rm-chart-explanation">
                    Comparación del número de entradas y salidas en los resultados filtrados.
                </p>

                <div class="rm-chart-row">
                    <div class="rm-chart-meta">
                        <span>📥 Entradas: <%= entradas %></span>
                        <span><%= porcentajeEntradas %>%</span>
                    </div>
                    <div class="rm-chart-track" aria-hidden="true">
                        <div class="rm-chart-fill rm-chart-entry"
                             style="width: <%= porcentajeEntradas %>%;"></div>
                    </div>
                </div>

                <div class="rm-chart-row">
                    <div class="rm-chart-meta">
                        <span>📤 Salidas: <%= salidas %></span>
                        <span><%= porcentajeSalidas %>%</span>
                    </div>
                    <div class="rm-chart-track" aria-hidden="true">
                        <div class="rm-chart-fill rm-chart-exit"
                             style="width: <%= porcentajeSalidas %>%;"></div>
                    </div>
                </div>

                <p class="rm-chart-note">
                    <% if (operacionesClasificadas == 0) { %>
                        No hay movimientos para los filtros seleccionados.
                    <% } else { %>
                        Los porcentajes se calculan por cantidad de operaciones, no por
                        unidades físicas de productos.
                    <% } %>
                </p>
            </div>
        </div>
    <% } else { %>
        <div class="rm-stats-footer" role="status">
            No se pudo obtener el resumen estadístico.
        </div>
    <% } %>
</section>
