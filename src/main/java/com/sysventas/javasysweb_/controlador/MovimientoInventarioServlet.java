
package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.MovimientoInventarioDAO;
import com.sysventas.javasysweb_.dao.ProductoDAO;
import com.sysventas.javasysweb_.dao.ResumenMovimientosDAO;
import com.sysventas.javasysweb_.dao.ReporteMovimientoProductoDAO;
import com.sysventas.javasysweb_.model.MovimientoInventario;
import com.sysventas.javasysweb_.model.ResumenMovimientos;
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
import java.util.UUID;

@WebServlet("/movimientos")
public class MovimientoInventarioServlet extends HttpServlet {

    private static final String CSRF_ATRIBUTO =
            "csrfMovimientos";

    private static final BigDecimal CANTIDAD_MAXIMA =
            new BigDecimal("999999999.999");

    private final MovimientoInventarioDAO movimientoDAO =
            new MovimientoInventarioDAO();

    private final ProductoDAO productoDAO =
            new ProductoDAO();

    private final ResumenMovimientosDAO resumenDAO =
            new ResumenMovimientosDAO();

    private final ReporteMovimientoProductoDAO reporteProductosDAO =
            new ReporteMovimientoProductoDAO();

    // ==========================================
    // CONSULTAR HISTORIAL Y ESTADISTICAS
    // ==========================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        Usuario usuario = verificarSesion(request, response);

        if (usuario == null) {
            return;
        }

        HttpSession sesion = request.getSession(false);

        if (!(sesion.getAttribute(CSRF_ATRIBUTO) instanceof String)) {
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

        colocarMensajeResultado(request);

        // Leer parametros de los filtros.
        String fechaInicioTexto =
                limpiar(request.getParameter("fechaInicio"));

        String fechaFinTexto =
                limpiar(request.getParameter("fechaFin"));

        String idProductoTexto =
                limpiar(request.getParameter("idProducto"));

        String tipoTexto =
                limpiar(request.getParameter("tipoMovimiento"))
                        .toUpperCase(Locale.ROOT);

        List<MovimientoInventario> movimientos;
        ResumenMovimientos resumen;

        try {

            try {
                LocalDate fechaInicio =
                        convertirFecha(fechaInicioTexto);

                LocalDate fechaFin =
                        convertirFecha(fechaFinTexto);

                Integer idProducto =
                        convertirIdProducto(idProductoTexto);

                String tipo =
                        convertirTipo(tipoTexto);

                if (fechaInicio != null
                        && fechaFin != null
                        && fechaInicio.isAfter(fechaFin)) {

                    throw new IllegalArgumentException(
                            "La fecha inicial no puede superar la final."
                    );
                }

                // Historial con los filtros aplicados.
                movimientos = movimientoDAO.listar(
                        fechaInicio,
                        fechaFin,
                        idProducto,
                        tipo
                );

                // Estadisticas con los mismos filtros.
                resumen = resumenDAO.obtenerResumen(
                        fechaInicio,
                        fechaFin,
                        idProducto,
                        tipo
                );

                // Reporte agrupado por producto con los mismos filtros.
                request.setAttribute(
                        "reporteProductos",
                        reporteProductosDAO.listar(
                                fechaInicio,
                                fechaFin,
                                idProducto,
                                tipo
                        )
                );

            } catch (IllegalArgumentException e) {

                request.setAttribute(
                        "error",
                        "Los filtros ingresados no son validos. "
                                + "Se muestra el historial completo."
                );

                // Recuperar el historial general.
                movimientos = movimientoDAO.listar();
                resumen = resumenDAO.obtenerResumen();

                // Si los filtros son invalidos,
                request.setAttribute(
                        "reporteProductos",
                        reporteProductosDAO.listar()
                );

                // Limpiar los filtros incorrectos.
                fechaInicioTexto = "";
                fechaFinTexto = "";
                idProductoTexto = "";
                tipoTexto = "";
            }

            // Valores para el formulario JSP.
            request.setAttribute(
                    "filtroFechaInicio",
                    fechaInicioTexto
            );

            request.setAttribute(
                    "filtroFechaFin",
                    fechaFinTexto
            );

            request.setAttribute(
                    "filtroIdProducto",
                    idProductoTexto
            );

            request.setAttribute(
                    "filtroTipoMovimiento",
                    tipoTexto
            );

            // Datos para la pagina.
            request.setAttribute(
                    "productos",
                    productoDAO.listar()
            );

            request.setAttribute(
                    "movimientos",
                    movimientos
            );

            request.setAttribute(
                    "totalFiltrado",
                    movimientos.size()
            );

            // Nuevo resumen obtenido de SQL Server.
            request.setAttribute(
                    "resumenMovimientos",
                    resumen
            );

            request.getRequestDispatcher(
                    "/WEB-INF/vistas/movimientos/lista.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            getServletContext().log(
                    "Error consultando movimientos y estadisticas",
                    e
            );

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "No fue posible cargar el inventario."
            );
        }
    }

    // ==========================================
    // REGISTRAR ENTRADAS Y SALIDAS
    // ==========================================

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws IOException {

        request.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");

        Usuario usuario = verificarSesion(request, response);

        if (usuario == null) {
            return;
        }

        if (!esAdministrador(usuario)) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Solo el Administrador puede registrar movimientos."
            );
            return;
        }

        HttpSession sesion = request.getSession(false);

        Object token = sesion.getAttribute(CSRF_ATRIBUTO);

        String tokenGuardado =
                token instanceof String
                        ? (String) token
                        : null;

        String tokenRecibido =
                request.getParameter("csrfToken");

        if (tokenGuardado == null
                || tokenRecibido == null
                || !tokenGuardado.equals(tokenRecibido)) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Solicitud no autorizada: token CSRF invalido."
            );
            return;
        }

        if (!"registrar".equals(request.getParameter("accion"))) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Accion no reconocida."
            );
            return;
        }

        int idProducto;
        BigDecimal cantidad;

        try {

            idProducto = Integer.parseInt(
                    request.getParameter("idProducto")
            );

            cantidad = new BigDecimal(
                    request.getParameter("cantidad").trim()
            );

        } catch (NumberFormatException | NullPointerException e) {

            redirigir(request, response, "invalido");
            return;
        }

        String tipo = limpiar(
                request.getParameter("tipoMovimiento")
        ).toUpperCase(Locale.ROOT);

        String observacion = limpiar(
                request.getParameter("observacion")
        );

        if (idProducto <= 0
                || !("ENTRADA".equals(tipo) || "SALIDA".equals(tipo))
                || cantidad.compareTo(BigDecimal.ZERO) <= 0
                || cantidad.compareTo(CANTIDAD_MAXIMA) > 0
                || cantidad.scale() > 3
                || observacion.length() > 250) {

            redirigir(request, response, "invalido");
            return;
        }

        try {

            // El usuario viene de la sesion.
            movimientoDAO.registrar(
                    idProducto,
                    usuario.getIdUsuario(),
                    tipo,
                    cantidad,
                    observacion
            );

            redirigir(request, response, "registrado");

        } catch (IllegalArgumentException e) {

            redirigir(request, response, "invalido");

        } catch (SQLException e) {

            getServletContext().log(
                    "Error registrando movimiento",
                    e
            );

            String mensaje = e.getMessage();

            if (mensaje != null
                    && mensaje.toLowerCase(Locale.ROOT)
                    .contains("existencias suficientes")) {

                redirigir(request, response, "sin-stock");

            } else {

                redirigir(request, response, "error");
            }
        }
    }

    // ==========================================
    // CONVERTIR FILTROS
    // ==========================================

    private LocalDate convertirFecha(String texto) {

        if (texto.isBlank()) {
            return null;
        }

        try {
            return LocalDate.parse(texto);
        } catch (DateTimeParseException e) {
            throw new IllegalArgumentException(
                    "Fecha incorrecta.", e
            );
        }
    }

    private Integer convertirIdProducto(String texto) {

        if (texto.isBlank() || "0".equals(texto)) {
            return null;
        }

        try {

            int id = Integer.parseInt(texto);

            if (id <= 0) {
                throw new IllegalArgumentException(
                        "Producto incorrecto."
                );
            }

            return id;

        } catch (NumberFormatException e) {

            throw new IllegalArgumentException(
                    "Producto incorrecto.", e
            );
        }
    }

    private String convertirTipo(String texto) {

        if (texto.isBlank() || "TODOS".equals(texto)) {
            return null;
        }

        if ("ENTRADA".equals(texto)
                || "SALIDA".equals(texto)) {
            return texto;
        }

        throw new IllegalArgumentException(
                "Tipo de movimiento incorrecto."
        );
    }

    // ==========================================
    // MENSAJES DE OPERACIONES
    // ==========================================

    private void colocarMensajeResultado(
            HttpServletRequest request
    ) {

        String resultado = request.getParameter("resultado");

        if ("registrado".equals(resultado)) {

            request.setAttribute(
                    "mensaje",
                    "Movimiento registrado correctamente. "
                            + "Las existencias fueron actualizadas."
            );

        } else if ("sin-stock".equals(resultado)) {

            request.setAttribute(
                    "error",
                    "La cantidad solicitada supera las "
                            + "existencias disponibles."
            );

        } else if ("invalido".equals(resultado)) {

            request.setAttribute(
                    "error",
                    "Revisa el producto, tipo de movimiento "
                            + "y cantidad ingresados."
            );

        } else if ("error".equals(resultado)) {

            request.setAttribute(
                    "error",
                    "No se pudo registrar el movimiento."
            );
        }
    }

    // ==========================================
    // REDIRECCION DESPUES DEL REGISTRO
    // ==========================================

    private void redirigir(
            HttpServletRequest request,
            HttpServletResponse response,
            String resultado
    ) throws IOException {

        response.sendRedirect(
                request.getContextPath()
                        + "/movimientos?resultado="
                        + resultado
        );
    }

    // ==========================================
    // SEGURIDAD DE SESION
    // ==========================================

    private Usuario verificarSesion(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws IOException {

        HttpSession sesion = request.getSession(false);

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

        Object valor = sesion.getAttribute("usuario");

        if (!(valor instanceof Usuario usuario)) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );
            return null;
        }

        if (usuario.isResetearClave()) {

            sesion.removeAttribute("usuario");
            sesion.setAttribute("usuarioPendiente", usuario);

            response.sendRedirect(
                    request.getContextPath() + "/cambiar-clave"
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

        return usuario;
    }

    private boolean esAdministrador(Usuario usuario) {

        return "Administrador".equalsIgnoreCase(
                usuario.getNombreRol()
        );
    }

    private String limpiar(String valor) {

        return valor == null
                ? ""
                : valor.trim();
    }
}
