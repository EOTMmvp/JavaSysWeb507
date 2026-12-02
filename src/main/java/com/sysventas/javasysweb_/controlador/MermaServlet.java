
package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.MermaDAO;
import com.sysventas.javasysweb_.dao.MovimientoInventarioDAO;
import com.sysventas.javasysweb_.dao.ProductoDAO;
import com.sysventas.javasysweb_.dao.ReporteMermaDAO;

import com.sysventas.javasysweb_.model.ReporteMerma;
import com.sysventas.javasysweb_.model.Usuario;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

/**
 * JAVASYSWEB 507
 *
 * MODULO DE MERMAS Y PERDIDAS
 *
 * Funcionalidades:
 * - Registro de mermas por Administrador.
 * - Consulta del historial.
 * - Reporte economico de perdidas.
 * - Filtros por fecha y motivo.
 * - Estadisticas calculadas con SQL Server.
 * - Verificacion de sesion, rol y token CSRF.
 */
@WebServlet("/mermas")
public class MermaServlet extends HttpServlet {

    private static final String CSRF_ATRIBUTO =
            "csrfMermas";

    private static final BigDecimal CANTIDAD_MAXIMA =
            new BigDecimal("999999999.999");

    private static final Set<String> MOTIVOS_VALIDOS =
            Set.of(
                    "ROTURA",
                    "VENCIMIENTO",
                    "DETERIORO",
                    "PERDIDA",
                    "OTRO"
            );

    private final MermaDAO mermaDAO =
            new MermaDAO();

    private final ProductoDAO productoDAO =
            new ProductoDAO();

    private final MovimientoInventarioDAO movimientoDAO =
            new MovimientoInventarioDAO();

    private final ReporteMermaDAO reporteMermaDAO =
            new ReporteMermaDAO();

    // =========================================
    // GET - MOSTRAR MODULO Y REPORTE
    // =========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");

        // 1. Verificar sesion

        Usuario usuario =
                verificarSesion(request, response);

        if (usuario == null) {
            return;
        }

        HttpSession sesion =
                request.getSession(false);

        // 2. Preparar token CSRF

        if (!(sesion.getAttribute(CSRF_ATRIBUTO)
                instanceof String)) {

            sesion.setAttribute(
                    CSRF_ATRIBUTO,
                    UUID.randomUUID().toString()
            );
        }

        request.setAttribute(
                "esAdministrador",
                esAdministrador(usuario)
        );

        request.setAttribute(
                "nombreUsuarioSesion",
                usuario.getNombreCompleto()
        );

        // 3. Mensajes despues del registro

        String resultado =
                request.getParameter("resultado");

        if ("registrado".equals(resultado)) {

            request.setAttribute(
                    "mensaje",
                    "Merma registrada correctamente. " +
                            "Las existencias fueron actualizadas."
            );

        } else if ("sin-stock".equals(resultado)) {

            request.setAttribute(
                    "error",
                    "No hay existencias suficientes " +
                            "para registrar esta merma."
            );

        } else if ("invalido".equals(resultado)) {

            request.setAttribute(
                    "error",
                    "Revisa el producto, motivo, " +
                            "cantidad y detalle ingresados."
            );

        } else if ("error".equals(resultado)) {

            request.setAttribute(
                    "error",
                    "No se pudo registrar la merma."
            );
        }

        // =====================================
        // 4. LEER FILTROS DEL REPORTE
        // =====================================

        String fechaInicioTexto =
                limpiar(request.getParameter("fechaInicio"));

        String fechaFinTexto =
                limpiar(request.getParameter("fechaFin"));

        String motivo =
                limpiar(request.getParameter("motivo"))
                        .toUpperCase(Locale.ROOT);

        LocalDate fechaInicio = null;
        LocalDate fechaFin = null;

        boolean filtrosValidos = true;

        try {

            if (!fechaInicioTexto.isEmpty()) {
                fechaInicio =
                        LocalDate.parse(fechaInicioTexto);
            }

            if (!fechaFinTexto.isEmpty()) {
                fechaFin =
                        LocalDate.parse(fechaFinTexto);
            }

        } catch (DateTimeParseException e) {

            filtrosValidos = false;
        }

        if (fechaInicio != null &&
                fechaFin != null &&
                fechaInicio.isAfter(fechaFin)) {

            filtrosValidos = false;
        }

        if (!motivo.isEmpty() &&
                !MOTIVOS_VALIDOS.contains(motivo)) {

            filtrosValidos = false;
        }

        if (!filtrosValidos) {

            request.setAttribute(
                    "error",
                    "Los filtros del reporte no son validos. " +
                            "Revisa las fechas y el motivo seleccionado."
            );

            // Ante filtros invalidos,
            // mostrar el reporte completo.

            fechaInicio = null;
            fechaFin = null;
            motivo = "";

            fechaInicioTexto = "";
            fechaFinTexto = "";
        }

        request.setAttribute(
                "filtroFechaInicio",
                fechaInicioTexto
        );

        request.setAttribute(
                "filtroFechaFin",
                fechaFinTexto
        );

        request.setAttribute(
                "filtroMotivo",
                motivo
        );

        // =====================================
        // 5. CONSULTAR SQL SERVER
        // =====================================

        try {

            request.setAttribute(
                    "productos",
                    productoDAO.listar()
            );

            // Historial utilizado por el JSP actual.

            request.setAttribute(
                    "movimientos",
                    movimientoDAO.listar()
            );

            // Nuevo reporte economico.

            List<ReporteMerma> reporte =
                    reporteMermaDAO.listar(
                            fechaInicio,
                            fechaFin,
                            motivo
                    );

            request.setAttribute(
                    "reporteMermas",
                    reporte
            );

            // =================================
            // 6. CALCULAR INDICADORES
            // =================================

            BigDecimal costoTotal =
                    BigDecimal.ZERO;

            BigDecimal cantidadTotal =
                    BigDecimal.ZERO;

            int totalRoturas = 0;
            int totalVencimientos = 0;
            int totalDeterioros = 0;
            int totalPerdidas = 0;
            int totalOtros = 0;

            for (ReporteMerma merma : reporte) {

                if (merma.getCostoEstimadoActual()
                        != null) {

                    costoTotal = costoTotal.add(
                            merma.getCostoEstimadoActual()
                    );
                }

                if (merma.getCantidad() != null) {

                    cantidadTotal = cantidadTotal.add(
                            merma.getCantidad()
                    );
                }

                String motivoMerma =
                        merma.getMotivo();

                if ("ROTURA".equals(motivoMerma)) {
                    totalRoturas++;

                } else if ("VENCIMIENTO".equals(motivoMerma)) {
                    totalVencimientos++;

                } else if ("DETERIORO".equals(motivoMerma)) {
                    totalDeterioros++;

                } else if ("PERDIDA".equals(motivoMerma)) {
                    totalPerdidas++;

                } else if ("OTRO".equals(motivoMerma)) {
                    totalOtros++;
                }
            }

            request.setAttribute(
                    "costoTotalMermas",
                    costoTotal
            );

            request.setAttribute(
                    "cantidadTotalMermas",
                    cantidadTotal
            );

            request.setAttribute(
                    "totalMermasReporte",
                    reporte.size()
            );

            request.setAttribute(
                    "totalRoturasReporte",
                    totalRoturas
            );

            request.setAttribute(
                    "totalVencimientosReporte",
                    totalVencimientos
            );

            request.setAttribute(
                    "totalDeteriorosReporte",
                    totalDeterioros
            );

            request.setAttribute(
                    "totalPerdidasReporte",
                    totalPerdidas
            );

            request.setAttribute(
                    "totalOtrosReporte",
                    totalOtros
            );

            // =================================
            // 7. MOSTRAR JSP
            // =================================

            request.getRequestDispatcher(
                    "/WEB-INF/vistas/mermas/lista.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            getServletContext().log(
                    "Error consultando el reporte de mermas",
                    e
            );

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "No fue posible cargar el reporte."
            );
        }
    }

    // =========================================
    // POST - REGISTRAR MERMA
    // =========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws IOException {

        request.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");

        // 1. Verificar sesion

        Usuario usuario =
                verificarSesion(request, response);

        if (usuario == null) {
            return;
        }

        // 2. Solo Administrador

        if (!esAdministrador(usuario)) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Solo el Administrador puede registrar mermas."
            );

            return;
        }

        // 3. Verificar CSRF

        HttpSession sesion =
                request.getSession(false);

        Object tokenGuardado =
                sesion.getAttribute(CSRF_ATRIBUTO);

        String tokenRecibido =
                request.getParameter("csrfToken");

        if (!(tokenGuardado instanceof String)
                || tokenRecibido == null
                || !tokenGuardado.equals(tokenRecibido)) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Token CSRF invalido."
            );

            return;
        }

        // 4. Validar accion

        if (!"registrar".equals(
                request.getParameter("accion"))) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Accion no reconocida."
            );

            return;
        }

        // 5. Recuperar datos

        int idProducto;
        BigDecimal cantidad;

        try {

            idProducto = Integer.parseInt(
                    request.getParameter("idProducto")
            );

            cantidad = new BigDecimal(
                    request.getParameter("cantidad").trim()
            );

        } catch (NumberFormatException
                 | NullPointerException e) {

            redirigir(request, response, "invalido");
            return;
        }

        String motivo =
                limpiar(request.getParameter("motivo"))
                        .toUpperCase(Locale.ROOT);

        String detalle =
                limpiar(request.getParameter("detalle"));

        // 6. Validaciones

        if (idProducto <= 0
                || cantidad.compareTo(BigDecimal.ZERO) <= 0
                || cantidad.compareTo(CANTIDAD_MAXIMA) > 0
                || cantidad.scale() > 3
                || !MOTIVOS_VALIDOS.contains(motivo)
                || detalle.length() > 180
                || ("OTRO".equals(motivo)
                && detalle.isEmpty())) {

            redirigir(request, response, "invalido");
            return;
        }

        // =====================================
        // 7. REGISTRAR EN SQL SERVER
        // =====================================

        try {

            mermaDAO.registrar(
                    idProducto,
                    usuario.getIdUsuario(),
                    motivo,
                    cantidad,
                    detalle
            );

            redirigir(
                    request,
                    response,
                    "registrado"
            );

        } catch (IllegalArgumentException e) {

            redirigir(
                    request,
                    response,
                    "invalido"
            );

        } catch (SQLException e) {

            getServletContext().log(
                    "Error registrando merma",
                    e
            );

            String mensaje = e.getMessage();

            if (mensaje != null &&
                    mensaje.toLowerCase(Locale.ROOT)
                            .contains("existencias suficientes")) {

                redirigir(
                        request,
                        response,
                        "sin-stock"
                );

            } else {

                redirigir(
                        request,
                        response,
                        "error"
                );
            }
        }
    }

    // =========================================
    // METODOS AUXILIARES
    // =========================================

    private String limpiar(String valor) {

        return valor == null
                ? ""
                : valor.trim();
    }

    private void redirigir(
            HttpServletRequest request,
            HttpServletResponse response,
            String resultado
    ) throws IOException {

        response.sendRedirect(
                request.getContextPath()
                        + "/mermas?resultado="
                        + resultado
        );
    }

    private Usuario verificarSesion(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws IOException {

        HttpSession sesion =
                request.getSession(false);

        if (sesion == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return null;
        }

        if (sesion.getAttribute("usuarioPendiente")
                instanceof Usuario) {

            response.sendRedirect(
                    request.getContextPath() + "/cambiar-clave"
            );

            return null;
        }

        Object valor =
                sesion.getAttribute("usuario");

        if (!(valor instanceof Usuario usuario)) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return null;
        }

        if (!usuario.isActivo()) {

            sesion.invalidate();

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return null;
        }

        if (usuario.isResetearClave()) {

            sesion.removeAttribute("usuario");

            sesion.setAttribute(
                    "usuarioPendiente",
                    usuario
            );

            response.sendRedirect(
                    request.getContextPath() + "/cambiar-clave"
            );

            return null;
        }

        return usuario;
    }

    private boolean esAdministrador(Usuario usuario) {

        return "Administrador".equalsIgnoreCase(
                usuario.getNombreRol()
        );
    }
}
