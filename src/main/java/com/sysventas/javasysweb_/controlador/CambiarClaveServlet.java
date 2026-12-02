
package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.CambiarClaveDAO;
import com.sysventas.javasysweb_.dao.AutenticacionDAO;
import com.sysventas.javasysweb_.model.Usuario;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.UUID;

@WebServlet("/cambiar-clave")
public class CambiarClaveServlet extends HttpServlet {

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        HttpSession sesion = request.getSession(false);

        if (!tieneCambioPendiente(sesion)) {
            response.sendRedirect(
                    request.getContextPath() + "/login"
            );
            return;
        }

        sesion.setAttribute(
                "csrfCambioClave",
                UUID.randomUUID().toString()
        );

        mostrarFormulario(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");

        HttpSession sesion = request.getSession(false);

        if (!tieneCambioPendiente(sesion)) {
            response.sendRedirect(
                    request.getContextPath() + "/login"
            );
            return;
        }

        String token = (String)
                sesion.getAttribute("csrfCambioClave");

        if (token == null ||
                !token.equals(request.getParameter("csrfToken"))) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Solicitud no autorizada."
            );
            return;
        }

        Usuario usuario = (Usuario)
                sesion.getAttribute("usuarioPendiente");

        String nuevaClave =
                request.getParameter("nuevaClave");

        String confirmarClave =
                request.getParameter("confirmarClave");

        if (nuevaClave == null ||
                confirmarClave == null ||
                nuevaClave.isBlank() ||
                nuevaClave.length() < 10 ||
                nuevaClave.getBytes(StandardCharsets.UTF_8).length > 72 ||
                !nuevaClave.equals(confirmarClave)) {

            request.setAttribute(
                    "error",
                    "Las contraseñas deben coincidir, " +
                            "tener al menos 10 caracteres y no " +
                            "superar 72 bytes UTF-8."
            );

            mostrarFormulario(request, response);
            return;
        }

        try {
            // Impedir reutilizar la contraseña anterior.
            AutenticacionDAO autenticacion =
                    new AutenticacionDAO();

            if (autenticacion.autenticar(
                    usuario.getNombreUsuario(),
                    nuevaClave) != null) {

                request.setAttribute(
                        "error",
                        "La nueva contraseña debe ser " +
                                "diferente de la anterior."
                );

                mostrarFormulario(request, response);
                return;
            }

            CambiarClaveDAO dao = new CambiarClaveDAO();

            boolean actualizado = dao.cambiarClave(
                    usuario.getIdUsuario(),
                    nuevaClave
            );

            if (actualizado) {

                // Obligar a iniciar sesión nuevamente.
                sesion.invalidate();

                response.sendRedirect(
                        request.getContextPath() +
                                "/login?claveActualizada=1"
                );

            } else {

                request.setAttribute(
                        "error",
                        "No se pudo actualizar la contraseña."
                );

                mostrarFormulario(request, response);
            }

        } catch (SQLException e) {

            getServletContext().log(
                    "Error al actualizar la contraseña", e
            );

            request.setAttribute(
                    "error",
                    "Ocurrió un problema con SQL Server."
            );

            mostrarFormulario(request, response);
        }
    }

    private boolean tieneCambioPendiente(
            HttpSession sesion) {

        return sesion != null &&
                sesion.getAttribute("usuarioPendiente")
                        instanceof Usuario usuario &&
                usuario.isResetearClave();
    }

    private void mostrarFormulario(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher(
                "/WEB-INF/vistas/cambiar-clave.jsp"
        ).forward(request, response);
    }
}
