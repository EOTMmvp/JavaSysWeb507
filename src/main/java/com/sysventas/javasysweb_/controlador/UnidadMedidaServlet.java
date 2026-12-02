package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.CrudDAO;
import com.sysventas.javasysweb_.dao.UnidadMedidaDAO;
import com.sysventas.javasysweb_.model.UnidadMedida;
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

@WebServlet("/unidades")
public class UnidadMedidaServlet extends HttpServlet {

    // Referencia a la interfaz: polimorfismo.
    private final CrudDAO<UnidadMedida> dao = new UnidadMedidaDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setHeader("Cache-Control", "no-store");
        Usuario usuario = verificarSesion(request, response);
        if (usuario == null) return;

        HttpSession sesion = request.getSession(false);
        if (sesion.getAttribute("csrfUnidades") == null) {
            sesion.setAttribute("csrfUnidades", UUID.randomUUID().toString());
        }
        boolean administrador = esAdministrador(usuario);
        request.setAttribute("esAdministrador", administrador);
        String accion = request.getParameter("accion");
        if (accion == null) accion = "listar";

        try {
            switch (accion) {
                case "listar":
                    request.setAttribute("unidades", dao.listar());
                    String resultado = request.getParameter("resultado");
                    if ("guardado".equals(resultado))
                        request.setAttribute("mensaje", "Unidad guardada correctamente.");
                    else if ("desactivado".equals(resultado))
                        request.setAttribute("mensaje", "Unidad desactivada correctamente.");
                    else if ("no-encontrado".equals(resultado))
                        request.setAttribute("error", "La unidad no existe o ya está desactivada.");
                    request.getRequestDispatcher("/WEB-INF/vistas/unidades/lista.jsp")
                            .forward(request, response);
                    break;
                case "nuevo":
                    if (!administrador) { response.sendError(403); return; }
                    mostrarFormulario(request, response, new UnidadMedida(0, "", "", true));
                    break;
                case "editar":
                    if (!administrador) { response.sendError(403); return; }
                    int id = convertirId(request.getParameter("id"));
                    if (id <= 0) { response.sendError(400); return; }
                    UnidadMedida unidad = dao.obtenerPorId(id);
                    if (unidad == null) { response.sendError(404); return; }
                    mostrarFormulario(request, response, unidad);
                    break;
                default:
                    response.sendError(400);
            }
        } catch (SQLException e) {
            getServletContext().log("Error consultando unidades", e);
            response.sendError(500, "No se pudieron consultar las unidades.");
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
        String token = (String) sesion.getAttribute("csrfUnidades");
        if (token == null || !token.equals(request.getParameter("csrfToken"))) {
            response.sendError(403, "Solicitud no autorizada.");
            return;
        }
        String accion = request.getParameter("accion");
        if ("guardar".equals(accion)) guardar(request, response);
        else if ("desactivar".equals(accion)) desactivar(request, response);
        else response.sendError(400);
    }

    private void mostrarFormulario(HttpServletRequest request, HttpServletResponse response,
                                   UnidadMedida unidad) throws ServletException, IOException {
        request.setAttribute("unidad", unidad);
        request.setAttribute("esEdicion", unidad.getIdUnidadMedida() > 0);
        request.getRequestDispatcher("/WEB-INF/vistas/unidades/formulario.jsp")
                .forward(request, response);
    }

    private void guardar(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = convertirId(request.getParameter("idUnidadMedida"));
        if (id < 0) { response.sendError(400); return; }
        String nombre = limpiar(request.getParameter("nombreUnidad"));
        String abreviatura = limpiar(request.getParameter("abreviatura"));
        UnidadMedida unidad = new UnidadMedida(id, nombre, abreviatura, true);
        request.setAttribute("esAdministrador", true);

        try {
            if (nombre.isBlank() || nombre.length() > 60 || abreviatura.isBlank()
                    || abreviatura.length() > 15) {
                throw new IllegalArgumentException("Verifica el nombre (máximo 60) y la abreviatura (máximo 15).");
            }
            if (id > 0) {
                UnidadMedida anterior = dao.obtenerPorId(id);
                if (anterior == null) { response.sendError(404); return; }
                unidad.setActivo(anterior.isActivo());
            }
            if (dao.guardar(unidad) == null) throw new SQLException("No se recibió la unidad guardada.");
            response.sendRedirect(request.getContextPath() + "/unidades?resultado=guardado");
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", e.getMessage());
            mostrarFormulario(request, response, unidad);
        } catch (SQLException e) {
            getServletContext().log("Error guardando unidad", e);
            request.setAttribute("error", "No se pudo guardar. Comprueba que el nombre no esté repetido.");
            mostrarFormulario(request, response, unidad);
        }
    }

    private void desactivar(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int id = convertirId(request.getParameter("idUnidadMedida"));
        if (id <= 0) { response.sendError(400); return; }
        try {
            boolean exito = dao.desactivar(id);
            response.sendRedirect(request.getContextPath() + "/unidades?resultado="
                    + (exito ? "desactivado" : "no-encontrado"));
        } catch (SQLException e) {
            getServletContext().log("Error desactivando unidad", e);
            response.sendError(500, "No se pudo desactivar la unidad.");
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

