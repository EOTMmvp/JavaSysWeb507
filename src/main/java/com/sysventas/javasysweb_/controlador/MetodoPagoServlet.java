package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.CrudDAO;
import com.sysventas.javasysweb_.dao.MetodoPagoDAO;
import com.sysventas.javasysweb_.model.MetodoPago;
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

@WebServlet("/metodos-pago")
public class MetodoPagoServlet extends HttpServlet {

    private final CrudDAO<MetodoPago> dao = new MetodoPagoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setHeader("Cache-Control", "no-store");
        Usuario usuario = verificarSesion(request, response);
        if (usuario == null) return;

        HttpSession sesion = request.getSession(false);
        if (sesion.getAttribute("csrfMetodosPago") == null) {
            sesion.setAttribute("csrfMetodosPago", UUID.randomUUID().toString());
        }
        boolean administrador = esAdministrador(usuario);
        request.setAttribute("esAdministrador", administrador);
        String accion = request.getParameter("accion");
        if (accion == null) accion = "listar";

        try {
            switch (accion) {
                case "listar":
                    request.setAttribute("metodosPago", dao.listar());
                    String resultado = request.getParameter("resultado");
                    if ("guardado".equals(resultado))
                        request.setAttribute("mensaje", "Método de pago guardado correctamente.");
                    else if ("desactivado".equals(resultado))
                        request.setAttribute("mensaje", "Método de pago desactivado correctamente.");
                    else if ("noEncontrado".equals(resultado))
                        request.setAttribute("error", "El método no existe o ya está inactivo.");
                    else if ("errorDesactivar".equals(resultado))
                        request.setAttribute("error", "No se pudo desactivar el método de pago.");
                    request.getRequestDispatcher("/WEB-INF/vistas/metodos-pago/lista.jsp")
                            .forward(request, response);
                    break;
                case "nuevo":
                    if (!administrador) { response.sendError(403); return; }
                    mostrarFormulario(request, response, new MetodoPago(0, "", "", true));
                    break;
                case "editar":
                    if (!administrador) { response.sendError(403); return; }
                    int id = convertirId(request.getParameter("id"));
                    if (id <= 0) { response.sendError(400); return; }
                    MetodoPago metodo = dao.obtenerPorId(id);
                    if (metodo == null) { response.sendError(404); return; }
                    mostrarFormulario(request, response, metodo);
                    break;
                default:
                    response.sendError(400);
            }
        } catch (SQLException e) {
            getServletContext().log("Error consultando métodos de pago", e);
            response.sendError(500, "No se pudieron consultar los métodos de pago.");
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
        String token = (String) sesion.getAttribute("csrfMetodosPago");
        if (token == null || !token.equals(request.getParameter("csrfToken"))) {
            response.sendError(403, "Solicitud no autorizada."); return;
        }
        String accion = request.getParameter("accion");
        if ("guardar".equals(accion)) guardar(request, response);
        else if ("desactivar".equals(accion)) desactivar(request, response);
        else response.sendError(400);
    }

    private void mostrarFormulario(HttpServletRequest request, HttpServletResponse response,
                                   MetodoPago metodo) throws ServletException, IOException {
        request.setAttribute("metodoPago", metodo);
        request.setAttribute("esEdicion", metodo.getIdMetodoPago() > 0);
        request.getRequestDispatcher("/WEB-INF/vistas/metodos-pago/formulario.jsp")
                .forward(request, response);
    }

    private void guardar(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = convertirId(request.getParameter("idMetodoPago"));
        if (id < 0) { response.sendError(400); return; }
        String nombre = limpiar(request.getParameter("nombreMetodo"));
        String descripcion = limpiar(request.getParameter("descripcion"));
        MetodoPago metodo = new MetodoPago(id, nombre, descripcion, true);
        request.setAttribute("esAdministrador", true);

        try {
            if (nombre.isBlank() || nombre.length() > 60 || descripcion.length() > 200) {
                throw new IllegalArgumentException("El nombre admite hasta 60 caracteres y la descripción hasta 200.");
            }
            if (id > 0) {
                MetodoPago anterior = dao.obtenerPorId(id);
                if (anterior == null) { response.sendError(404); return; }
                metodo.setActivo(anterior.isActivo());
            }
            if (dao.guardar(metodo) == null) throw new SQLException("No se recibió el método guardado.");
            response.sendRedirect(request.getContextPath() + "/metodos-pago?resultado=guardado");
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", e.getMessage());
            mostrarFormulario(request, response, metodo);
        } catch (SQLException e) {
            getServletContext().log("Error guardando método de pago", e);
            request.setAttribute("error", "No se pudo guardar. Verifica que el nombre no esté repetido.");
            mostrarFormulario(request, response, metodo);
        }
    }

    private void desactivar(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int id = convertirId(request.getParameter("idMetodoPago"));
        if (id <= 0) { response.sendError(400); return; }
        try {
            boolean exito = dao.desactivar(id);
            response.sendRedirect(request.getContextPath() + "/metodos-pago?resultado="
                    + (exito ? "desactivado" : "noEncontrado"));
        } catch (SQLException e) {
            getServletContext().log("Error desactivando método de pago", e);
            response.sendRedirect(request.getContextPath() + "/metodos-pago?resultado=errorDesactivar");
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

