package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.CategoriaDAO;
import com.sysventas.javasysweb_.dao.ProductoDAO;
import com.sysventas.javasysweb_.model.Producto;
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
import java.util.UUID;

/**
 * Controlador de productos de JavaSysWeb 507.
 * Mantiene el CRUD, el stock minimo y agrega reactivacion.
 */
@WebServlet("/productos")
public class ProductoServlet extends HttpServlet {

    // Usamos el tipo concreto para acceder a reactivar(),
    // que no es parte de la interfaz CrudDAO.
    private final ProductoDAO productoDAO = new ProductoDAO();
    private final CategoriaDAO categoriaDAO = new CategoriaDAO();

    private static final BigDecimal STOCK_MINIMO_INICIAL =
            new BigDecimal("10.000");
    private static final BigDecimal MAXIMO_STOCK_MINIMO =
            new BigDecimal("999999999.999");

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");
        Usuario usuario = verificarSesion(request, response);
        if (usuario == null) return;

        HttpSession sesion = request.getSession(false);
        if (sesion.getAttribute("csrfProductos") == null) {
            sesion.setAttribute("csrfProductos", UUID.randomUUID().toString());
        }

        boolean administrador = esAdministrador(usuario);
        request.setAttribute("esAdministrador", administrador);

        String accion = request.getParameter("accion");
        if (accion == null || accion.isBlank()) accion = "listar";

        try {
            switch (accion) {
                case "listar" -> {
                    request.setAttribute("productos", productoDAO.listar());
                    String resultado = request.getParameter("resultado");
                    if ("guardado".equals(resultado)) {
                        request.setAttribute("mensaje", "Producto guardado correctamente.");
                    } else if ("desactivado".equals(resultado)) {
                        request.setAttribute("mensaje", "Producto desactivado correctamente.");
                    } else if ("reactivado".equals(resultado)) {
                        request.setAttribute("mensaje", "Producto reactivado correctamente.");
                    } else if ("noEncontrado".equals(resultado)) {
                        request.setAttribute("error", "El producto no existe o no se pudo modificar su estado.");
                    } else if ("errorDesactivar".equals(resultado)) {
                        request.setAttribute("error", "No se pudo desactivar el producto.");
                    } else if ("noReactivado".equals(resultado)) {
                        request.setAttribute("error", "No se pudo reactivar. Verifica que el producto esté inactivo y su categoría esté activa.");
                    } else if ("errorReactivar".equals(resultado)) {
                        request.setAttribute("error", "Ocurrió un error al reactivar el producto.");
                    }
                    request.getRequestDispatcher("/WEB-INF/vistas/productos/lista.jsp")
                            .forward(request, response);
                }
                case "nuevo" -> {
                    if (!administrador) {
                        response.sendError(HttpServletResponse.SC_FORBIDDEN);
                        return;
                    }
                    Producto nuevo = new Producto(
                            0, 0, "", "", "", BigDecimal.ZERO,
                            BigDecimal.ZERO, BigDecimal.ZERO, true
                    );
                    nuevo.setStockMinimo(STOCK_MINIMO_INICIAL);
                    mostrarFormulario(request, response, nuevo);
                }
                case "editar" -> {
                    if (!administrador) {
                        response.sendError(HttpServletResponse.SC_FORBIDDEN);
                        return;
                    }
                    int id = convertirId(request.getParameter("id"));
                    if (id <= 0) {
                        response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                        return;
                    }
                    Producto producto = productoDAO.obtenerPorId(id);
                    if (producto == null) {
                        response.sendError(HttpServletResponse.SC_NOT_FOUND);
                        return;
                    }
                    mostrarFormulario(request, response, producto);
                }
                default -> response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            }
        } catch (SQLException e) {
            getServletContext().log("Error consultando productos", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "No se pudieron consultar los productos.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");

        Usuario usuario = verificarSesion(request, response);
        if (usuario == null) return;
        if (!esAdministrador(usuario)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        HttpSession sesion = request.getSession(false);
        String tokenGuardado = (String) sesion.getAttribute("csrfProductos");
        String tokenRecibido = request.getParameter("csrfToken");
        if (tokenGuardado == null || !tokenGuardado.equals(tokenRecibido)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Token de seguridad no válido.");
            return;
        }

        String accion = request.getParameter("accion");
        if ("guardar".equals(accion)) {
            guardar(request, response);
        } else if ("desactivar".equals(accion)) {
            desactivar(request, response);
        } else if ("reactivar".equals(accion)) {
            reactivar(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }

    private void mostrarFormulario(HttpServletRequest request,
                                   HttpServletResponse response,
                                   Producto producto)
            throws SQLException, ServletException, IOException {

        request.setAttribute("categoriasActivas", categoriaDAO.listarActivos());
        request.setAttribute("producto", producto);
        request.setAttribute("esEdicion", producto.getIdProducto() > 0);
        request.getRequestDispatcher("/WEB-INF/vistas/productos/formulario.jsp")
                .forward(request, response);
    }

    private void guardar(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        int id = convertirId(request.getParameter("idProducto"));
        int idCategoria = convertirId(request.getParameter("idCategoria"));
        if (id < 0) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        String codigo = limpiar(request.getParameter("codigo"));
        String descripcion = limpiar(request.getParameter("descripcion"));
        BigDecimal compra = parsearDecimal(request.getParameter("precioCompra"));
        BigDecimal venta = parsearDecimal(request.getParameter("precioVenta"));
        BigDecimal cantidad = parsearDecimal(request.getParameter("cantidad"));
        String minimoTexto = request.getParameter("stockMinimo");

        Producto producto = new Producto(
                id, idCategoria, "", codigo, descripcion,
                compra, venta, cantidad, true
        );
        request.setAttribute("esAdministrador", true);

        try {
            if (idCategoria <= 0 || codigo.isBlank() || descripcion.isBlank()
                    || codigo.length() > 40 || descripcion.length() > 200
                    || compra == null || venta == null || cantidad == null) {
                throw new IllegalArgumentException(
                        "Completa los campos y comprueba los valores numéricos.");
            }
            if (compra.compareTo(BigDecimal.ZERO) < 0
                    || venta.compareTo(BigDecimal.ZERO) < 0
                    || cantidad.compareTo(BigDecimal.ZERO) < 0) {
                throw new IllegalArgumentException(
                        "Los precios y la cantidad no pueden ser negativos.");
            }

            BigDecimal minimoAnterior = STOCK_MINIMO_INICIAL;
            if (id > 0) {
                Producto anterior = productoDAO.obtenerPorId(id);
                if (anterior == null) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }
                // No reactivar un producto inactivo mediante una edición ordinaria.
                producto.setActivo(anterior.isActivo());
                minimoAnterior = anterior.getStockMinimo();
            }

            BigDecimal minimo = minimoTexto == null
                    ? minimoAnterior : parsearDecimal(minimoTexto);
            if (minimo == null || minimo.compareTo(BigDecimal.ZERO) < 0
                    || minimo.compareTo(MAXIMO_STOCK_MINIMO) > 0
                    || minimo.scale() > 3) {
                throw new IllegalArgumentException(
                        "El stock mínimo debe ser no negativo, con máximo tres decimales.");
            }
            producto.setStockMinimo(minimo);

            Producto guardado = productoDAO.guardar(producto);
            if (guardado == null) {
                throw new SQLException("El procedimiento no devolvió el producto guardado.");
            }
            response.sendRedirect(request.getContextPath()
                    + "/productos?resultado=guardado");

        } catch (IllegalArgumentException e) {
            request.setAttribute("error", e.getMessage());
            volverAlFormulario(request, response, producto);
        } catch (SQLException e) {
            getServletContext().log("Error guardando producto", e);
            request.setAttribute("error",
                    "No se pudo guardar. Comprueba el código, la categoría y los datos.");
            volverAlFormulario(request, response, producto);
        }
    }

    private void volverAlFormulario(HttpServletRequest request,
                                    HttpServletResponse response,
                                    Producto producto)
            throws ServletException, IOException {
        try {
            mostrarFormulario(request, response, producto);
        } catch (SQLException e) {
            getServletContext().log("Error cargando categorías", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "No se pudieron cargar las categorías.");
        }
    }

    private void desactivar(HttpServletRequest request,
                            HttpServletResponse response)
            throws IOException {
        int id = convertirId(request.getParameter("idProducto"));
        if (id <= 0) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        try {
            boolean exito = productoDAO.desactivar(id);
            response.sendRedirect(request.getContextPath() + "/productos?resultado="
                    + (exito ? "desactivado" : "noEncontrado"));
        } catch (SQLException e) {
            getServletContext().log("Error desactivando producto", e);
            response.sendRedirect(request.getContextPath()
                    + "/productos?resultado=errorDesactivar");
        }
    }

    /**
     * Reactiva un producto inactivo usando el procedimiento almacenado.
     * El acceso y el CSRF se verifican antes en doPost().
     */
    private void reactivar(HttpServletRequest request,
                           HttpServletResponse response)
            throws IOException {
        int id = convertirId(request.getParameter("idProducto"));
        if (id <= 0) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        try {
            boolean exito = productoDAO.reactivar(id);
            response.sendRedirect(request.getContextPath()
                    + "/productos?resultado="
                    + (exito ? "reactivado" : "noReactivado"));
        } catch (SQLException e) {
            getServletContext().log("Error reactivando producto", e);
            response.sendRedirect(request.getContextPath()
                    + "/productos?resultado=errorReactivar");
        }
    }

    private Usuario verificarSesion(HttpServletRequest request,
                                    HttpServletResponse response)
            throws IOException {
        HttpSession sesion = request.getSession(false);
        if (sesion == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return null;
        }
        if (sesion.getAttribute("usuarioPendiente") instanceof Usuario) {
            response.sendRedirect(request.getContextPath() + "/cambiar-clave");
            return null;
        }
        Object dato = sesion.getAttribute("usuario");
        if (!(dato instanceof Usuario usuario)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return null;
        }
        if (usuario.isResetearClave()) {
            sesion.removeAttribute("usuario");
            sesion.setAttribute("usuarioPendiente", usuario);
            response.sendRedirect(request.getContextPath() + "/cambiar-clave");
            return null;
        }
        return usuario;
    }

    private boolean esAdministrador(Usuario usuario) {
        return "Administrador".equalsIgnoreCase(usuario.getNombreRol());
    }

    private int convertirId(String valor) {
        try {
            return Integer.parseInt(valor);
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private BigDecimal parsearDecimal(String valor) {
        if (valor == null || valor.isBlank()) return null;
        try {
            return new BigDecimal(valor.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private String limpiar(String valor) {
        return valor == null ? "" : valor.trim();
    }
}


