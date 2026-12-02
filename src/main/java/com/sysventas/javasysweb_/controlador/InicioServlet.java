
package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.model.Usuario;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.UUID;

import com.sysventas.javasysweb_.dao.DashboardDAO;
import com.sysventas.javasysweb_.model.ResumenDashboard;
import java.sql.SQLException;


@WebServlet("/inicio")
public class InicioServlet extends HttpServlet {

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader(
                "Cache-Control",
                "no-store, no-cache, must-revalidate"
        );

        HttpSession sesion = request.getSession(false);

        // No permitir acceso sin sesión.
        if (sesion == null) {
            response.sendRedirect(
                    request.getContextPath() + "/login"
            );
            return;
        }

        // Priorizar cambios de contraseña pendientes.
        if (sesion.getAttribute("usuarioPendiente")
                instanceof Usuario) {

            response.sendRedirect(
                    request.getContextPath() + "/cambiar-clave"
            );
            return;
        }

        Object dato = sesion.getAttribute("usuario");

        if (!(dato instanceof Usuario usuario)) {
            response.sendRedirect(
                    request.getContextPath() + "/login"
            );
            return;
        }

        // Impedir acceso con cambio pendiente.
        if (usuario.isResetearClave()) {

            sesion.removeAttribute("usuario");
            sesion.setAttribute("usuarioPendiente", usuario);

            response.sendRedirect(
                    request.getContextPath() + "/cambiar-clave"
            );
            return;
        }

        // Token para cerrar sesión de forma segura.
        if (sesion.getAttribute("csrfLogout") == null) {
            sesion.setAttribute(
                    "csrfLogout",
                    UUID.randomUUID().toString()
            );
        }

        request.setAttribute(
                "nombreSeguro",
                escaparHtml(usuario.getNombreCompleto())
        );

        request.setAttribute(
                "rolSeguro",
                escaparHtml(usuario.getNombreRol())
        );

// =============================================
// ESTADÍSTICAS REALES DEL PANEL PRINCIPAL
// =============================================

        try {

            DashboardDAO dashboardDAO = new DashboardDAO();

            ResumenDashboard resumen =
                    dashboardDAO.obtenerResumen();

            request.setAttribute(
                    "resumenDashboard",
                    resumen
            );

        } catch (SQLException e) {

            getServletContext().log(
                    "Error al consultar el resumen del dashboard",
                    e
            );

            request.setAttribute(
                    "errorDashboard",
                    "No se pudieron cargar las estadísticas. " +
                            "Comprueba la conexión con SQL Server."
            );
        }


        request.getRequestDispatcher(
                "/WEB-INF/vistas/inicio.jsp"
        ).forward(request, response);
    }

    private String escaparHtml(String valor) {
        if (valor == null) return "";

        return valor.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
}
