
package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.AutenticacionDAO;
import com.sysventas.javasysweb_.model.Usuario;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");

        HttpSession sesion = request.getSession(false);

        // Si tiene un cambio de contraseña pendiente
        if (sesion != null &&
                sesion.getAttribute("usuarioPendiente")
                        instanceof Usuario) {

            response.sendRedirect(
                    request.getContextPath() + "/cambiar-clave"
            );
            return;
        }

        // Si ya inició sesión correctamente
        if (sesion != null &&
                sesion.getAttribute("usuario")
                        instanceof Usuario) {

            response.sendRedirect(
                    request.getContextPath() + "/inicio"
            );
            return;
        }

        // Mensaje después de cambiar la contraseña
        if ("1".equals(
                request.getParameter("claveActualizada"))) {

            request.setAttribute(
                    "aviso",
                    "Contraseña actualizada correctamente. " +
                            "Inicia sesión con tu nueva contraseña."
            );
        }

        mostrarLogin(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");

        String nombreUsuario =
                request.getParameter("nombreUsuario");

        String clave =
                request.getParameter("clave");

        // Validar que los campos no estén vacíos
        if (nombreUsuario == null ||
                nombreUsuario.isBlank() ||
                clave == null ||
                clave.isBlank()) {

            request.setAttribute(
                    "error",
                    "Debes ingresar usuario y contraseña."
            );

            mostrarLogin(request, response);
            return;
        }

        try {

            // Consultar SQL Server y verificar BCrypt
            AutenticacionDAO dao =
                    new AutenticacionDAO();

            Usuario usuario = dao.autenticar(
                    nombreUsuario.trim(),
                    clave
            );

            if (usuario == null) {

                request.setAttribute(
                        "error",
                        "Usuario o contraseña incorrectos, " +
                                "o cuenta inactiva."
                );

                mostrarLogin(request, response);
                return;
            }

            // Evitar reutilizar una sesión anterior
            HttpSession anterior =
                    request.getSession(false);

            if (anterior != null) {
                anterior.invalidate();
            }

            HttpSession sesion =
                    request.getSession(true);

            // Comprobar si debe cambiar la contraseña
            if (usuario.isResetearClave()) {

                // Sesión temporal de 10 minutos
                sesion.setMaxInactiveInterval(600);

                sesion.setAttribute(
                        "usuarioPendiente",
                        usuario
                );

                response.sendRedirect(
                        request.getContextPath() +
                                "/cambiar-clave"
                );

                return;
            }

            // Usuario autenticado sin cambio pendiente
            sesion.setMaxInactiveInterval(1800);

            sesion.setAttribute(
                    "usuario",
                    usuario
            );

            response.sendRedirect(
                    request.getContextPath() + "/inicio"
            );

        } catch (SQLException e) {

            getServletContext().log(
                    "Error al autenticar usuario", e
            );

            request.setAttribute(
                    "error",
                    "No se pudo verificar el acceso. " +
                            "Inténtalo más tarde."
            );

            mostrarLogin(request, response);
        }
    }

    private void mostrarLogin(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher(
                "/WEB-INF/vistas/login.jsp"
        ).forward(request, response);
    }
}

