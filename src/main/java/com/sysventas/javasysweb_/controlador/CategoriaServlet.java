package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.CategoriaDAO;
import com.sysventas.javasysweb_.dao.CrudDAO;
import com.sysventas.javasysweb_.dao.UnidadMedidaDAO;
import com.sysventas.javasysweb_.model.Categoria;
import com.sysventas.javasysweb_.model.Usuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.UUID;

@WebServlet("/categorias")
public class CategoriaServlet extends HttpServlet {

    private final CrudDAO<Categoria> categoriaDAO = new CategoriaDAO();
    private final UnidadMedidaDAO unidadDAO = new UnidadMedidaDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setHeader("Cache-Control", "no-store");
        Usuario usuario = verificarSesion(request, response);
        if (usuario == null) return;

        HttpSession sesion = request.getSession(false);
        if (sesion.getAttribute("csrfCategorias") == null) {
            sesion.setAttribute("csrfCategorias", UUID.randomUUID().toString());
        }
        boolean administrador = esAdministrador(usuario);
        request.setAttribute("esAdministrador", administrador);
        String accion = request.getParameter("accion");
        if (accion == null) accion = "listar";

        try {
            switch (accion) {
                case "listar":
                    request.setAttribute("categorias", categoriaDAO.listar());
                    String resultado = request.getParameter("resultado");
                    if ("guardado".equals(resultado))
                        request.setAttribute("mensaje", "Categoría guardada correctamente.");
                    else if ("desactivado".equals(resultado))
                        request.setAttribute("mensaje", "Categoría desactivada correctamente.");
                    else if ("noEncontrado".equals(resultado))
                        request.setAttribute("error", "La categoría no existe o ya está inactiva.");
                    else if ("errorDesactivar".equals(resultado))
                        request.setAttribute("error", "No se puede desactivar una categoría con productos activos.");
                    request.getRequestDispatcher("/WEB-INF/vistas/categorias/lista.jsp")
                            .forward(request, response);
                    break;
                case "nuevo":
                    if (!administrador) { response.sendError(403); return; }
                    mostrarFormulario(request, response, new Categoria(0, 0, "", "", "", true));
                    break;
                case "editar":
                    if (!administrador) { response.sendError(403); return; }
                    int id = convertirId(request.getParameter("id"));
                    if (id <= 0) { response.sendError(400); return; }
                    Categoria categoria = categoriaDAO.obtenerPorId(id);
                    if (categoria == null) { response.sendError(404); return; }
                    mostrarFormulario(request, response, categoria);
                    break;
                default:
                    response.sendError(400);
            }
        } catch (SQLException e) {
            getServletContext().log("Error consultando categorías", e);
            response.sendError(500, "No se pudieron consultar las categorías.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");
        Usuario usuario = verificarSesion(request, response);
        if (usuario == null) return;
        if (!esAdministrador(usuario)) { response.sendError(403); return; }

        HttpSession sesion = request.getSession(false);
        String token = (String) sesion.getAttribute("csrfCategorias");
        if (token == null || !token.equals(request.getParameter("csrfToken"))) {
            response.sendError(403, "Solicitud no autorizada."); return;
        }
        String accion = request.getParameter("accion");
        if ("guardar".equals(accion)) guardar(request, response);
        else if ("desactivar".equals(accion)) desactivar(request, response);
        else response.sendError(400);
    }

    // Aquí se aplica realmente listarActivos() de DaoBase.
    private void cargarUnidadesActivas(HttpServletRequest request) throws SQLException {
        request.setAttribute("unidadesActivas", unidadDAO.listarActivos());
    }

    private void mostrarFormulario(HttpServletRequest request, HttpServletResponse response,
                                   Categoria categoria)
            throws SQLException, ServletException, IOException {
        cargarUnidadesActivas(request);
        request.setAttribute("categoria", categoria);
        request.setAttribute("esEdicion", categoria.getIdCategoria() > 0);
        request.getRequestDispatcher("/WEB-INF/vistas/categorias/formulario.jsp")
                .forward(request, response);
    }

    private void guardar(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = convertirId(request.getParameter("idCategoria"));
        int idUnidad = convertirId(request.getParameter("idUnidadMedida"));
        if (id < 0) { response.sendError(400); return; }
        String nombre = limpiar(request.getParameter("nombreCategoria"));
        String descripcion = limpiar(request.getParameter("descripcion"));
        Categoria categoria = new Categoria(id, idUnidad, "", nombre, descripcion, true);
        request.setAttribute("esAdministrador", true);

        try {
            if (idUnidad <= 0 || nombre.isBlank() || nombre.length() > 100
                    || descripcion.length() > 250) {
                throw new IllegalArgumentException(
                        "Completa el nombre (máximo 100), la descripción (máximo 250) y la unidad.");
            }
            if (id > 0) {
                Categoria anterior = categoriaDAO.obtenerPorId(id);
                if (anterior == null) { response.sendError(404); return; }
                categoria.setActivo(anterior.isActivo());
            }
            if (categoriaDAO.guardar(categoria) == null)
                throw new SQLException("No se recibió la categoría guardada.");
            response.sendRedirect(request.getContextPath() + "/categorias?resultado=guardado");
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", e.getMessage());
            volverAlFormulario(request, response, categoria);
        } catch (SQLException e) {
            getServletContext().log("Error guardando categoría", e);
            request.setAttribute("error", "No se pudo guardar. Verifica nombre único y unidad activa.");
            volverAlFormulario(request, response, categoria);
        }
    }

    private void volverAlFormulario(HttpServletRequest request, HttpServletResponse response,
                                    Categoria categoria) throws ServletException, IOException {
        try {
            mostrarFormulario(request, response, categoria);
        } catch (SQLException e) {
            getServletContext().log("Error cargando unidades activas", e);
            response.sendError(500, "No se pudieron cargar las unidades.");
        }
    }

    private void desactivar(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int id = convertirId(request.getParameter("idCategoria"));
        if (id <= 0) { response.sendError(400); return; }
        try {
            boolean exito = categoriaDAO.desactivar(id);
            response.sendRedirect(request.getContextPath() + "/categorias?resultado="
                    + (exito ? "desactivado" : "noEncontrado"));
        } catch (SQLException e) {
            getServletContext().log("Error desactivando categoría", e);
            response.sendRedirect(request.getContextPath() + "/categorias?resultado=errorDesactivar");
        }
    }

    private Usuario verificarSesion(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession sesion = request.getSession(false);
        if (sesion == null) { response.sendRedirect(request.getContextPath() + "/login"); return null; }
        if (sesion.getAttribute("usuarioPendiente") instanceof Usuario) {
            response.sendRedirect(request.getContextPath() + "/cambiar-clave"); return null;
        }
        Object dato = sesion.getAttribute("usuario");
        if (!(dato instanceof Usuario usuario)) {
            response.sendRedirect(request.getContextPath() + "/login"); return null;
        }
        if (usuario.isResetearClave()) {
            sesion.removeAttribute("usuario");
            sesion.setAttribute("usuarioPendiente", usuario);
            response.sendRedirect(request.getContextPath() + "/cambiar-clave"); return null;
        }
        return usuario;
    }

    private boolean esAdministrador(Usuario usuario) {
        return "Administrador".equalsIgnoreCase(usuario.getNombreRol());
    }

    private int convertirId(String valor) {
        try { return Integer.parseInt(valor); }
        catch (NumberFormatException e) { return -1; }
    }

    private String limpiar(String valor) {
        return valor == null ? "" : valor.trim();
    }
}
