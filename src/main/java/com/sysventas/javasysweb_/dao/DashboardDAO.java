
package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionDB;
import com.sysventas.javasysweb_.model.ResumenDashboard;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * Acceso a datos del dashboard principal.
 *
 * Obtiene los indicadores desde
 * dbo.sp_Dashboard_Resumen.
 */
public class DashboardDAO {

    // =====================================
    // PROCEDIMIENTO ALMACENADO
    // =====================================

    private static final String SP_RESUMEN =
            "{call dbo.sp_Dashboard_Resumen}";

    // =====================================
    // CONSULTAR RESUMEN GENERAL
    // =====================================

    public ResumenDashboard obtenerResumen()
            throws SQLException {

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(SP_RESUMEN);

                ResultSet resultado =
                        sentencia.executeQuery()
        ) {

            if (!resultado.next()) {

                throw new SQLException(
                        "El procedimiento del dashboard " +
                                "no devolvió resultados."
                );
            }

            // =====================================
            // RECUPERAR INDICADORES
            // =====================================

            int productosActivos =
                    resultado.getInt(
                            "ProductosActivos"
                    );

            int productosStockBajo =
                    resultado.getInt(
                            "ProductosStockBajo"
                    );

            int categoriasActivas =
                    resultado.getInt(
                            "CategoriasActivas"
                    );

            int unidadesActivas =
                    resultado.getInt(
                            "UnidadesActivas"
                    );

            int metodosPagoActivos =
                    resultado.getInt(
                            "MetodosPagoActivos"
                    );

            BigDecimal valorInventario =
                    resultado.getBigDecimal(
                            "ValorInventarioCosto"
                    );

            // =====================================
            // CREAR OBJETO DEL MODELO
            // =====================================

            return new ResumenDashboard(
                    productosActivos,
                    productosStockBajo,
                    categoriasActivas,
                    unidadesActivas,
                    metodosPagoActivos,
                    valorInventario
            );
        }
    }
}
