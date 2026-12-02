
package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.ReposicionDAO;
import com.sysventas.javasysweb_.model.ReposicionProducto;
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
import java.util.List;

/**
 * JAVASYSWEB 507
 *
 * Controlador del módulo Reposición Inteligente.
 *
 * Funciones:
 * - Verificar la sesión del usuario.
 * - Consultar los productos que necesitan reposición.
 * - Calcular indicadores generales.
 * - Mostrar las recomendaciones en una vista JSP.
 *
 * Administrador y Empleado pueden consultar.
 *
 * Este módulo no modifica existencias.
 */
@WebServlet("/reposicion")
public class ReposicionServlet extends HttpServlet {

    private final ReposicionDAO reposicionDAO =
            new ReposicionDAO();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-store");
        response.setCharacterEncoding("UTF-8");

        // =========================================
        // 1. VERIFICAR SESIÓN
        // =========================================

        HttpSession sesion = request.getSession(false);

        if (sesion == null) {
            response.sendRedirect(
                    request.getContextPath() + "/login"
            );
            return;
        }

        // Usuario que debe cambiar su contraseña.
        if (sesion.getAttribute("usuarioPendiente")
                instanceof Usuario) {

            response.sendRedirect(
                    request.getContextPath() + "/cambiar-clave"
            );
            return;
        }

        Object valorUsuario =
                sesion.getAttribute("usuario");

        if (!(valorUsuario instanceof Usuario usuario)) {
            response.sendRedirect(
                    request.getContextPath() + "/login"
            );
            return;
        }

        if (!usuario.isActivo()) {
            sesion.invalidate();

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );
            return;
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
            return;
        }

        // =========================================
        // 2. INFORMACIÓN DEL USUARIO
        // =========================================

        boolean esAdministrador =
                "Administrador".equalsIgnoreCase(
                        usuario.getNombreRol()
                );

        request.setAttribute(
                "esAdministrador",
                esAdministrador
        );

        request.setAttribute(
                "nombreUsuarioSesion",
                usuario.getNombreCompleto()
        );

        // =========================================
        // 3. CONSULTAR REPOSICIÓN
        // =========================================

        try {

            List<ReposicionProducto> productos =
                    reposicionDAO.listar();

            // =====================================
            // 4. CALCULAR INDICADORES
            // =====================================

            int totalProductos = productos.size();
            int productosAgotados = 0;
            int productosStockBajo = 0;

            BigDecimal cantidadTotalReponer =
                    BigDecimal.ZERO;

            BigDecimal costoTotalReposicion =
                    BigDecimal.ZERO;

            for (ReposicionProducto producto : productos) {

                if (producto.isAgotado()) {
                    productosAgotados++;
                } else {
                    productosStockBajo++;
                }

                if (producto.getCantidadReponer() != null) {

                    cantidadTotalReponer =
                            cantidadTotalReponer.add(
                                    producto.getCantidadReponer()
                            );
                }

                if (producto.getCostoReposicion() != null) {

                    costoTotalReposicion =
                            costoTotalReposicion.add(
                                    producto.getCostoReposicion()
                            );
                }
            }

            // =====================================
            // 5. ENVIAR DATOS A LA VISTA
            // =====================================

            request.setAttribute(
                    "productosReposicion",
                    productos
            );

            request.setAttribute(
                    "totalProductos",
                    totalProductos
            );

            request.setAttribute(
                    "productosAgotados",
                    productosAgotados
            );

            request.setAttribute(
                    "productosStockBajo",
                    productosStockBajo
            );

            request.setAttribute(
                    "cantidadTotalReponer",
                    cantidadTotalReponer
            );

            request.setAttribute(
                    "costoTotalReposicion",
                    costoTotalReposicion
            );

            // =====================================
            // 6. MOSTRAR PÁGINA
            // =====================================

            request.getRequestDispatcher(
                    "/WEB-INF/vistas/reposicion/lista.jsp"
            ).forward(request, response);

        } catch (SQLException e) {

            getServletContext().log(
                    "Error consultando la reposicion",
                    e
            );

            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "No fue posible consultar las recomendaciones de reposición."
            );
        }
    }
}
