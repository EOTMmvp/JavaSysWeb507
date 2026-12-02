
package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionDB;
import com.sysventas.javasysweb_.model.ResumenMovimientos;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.Date;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Locale;

/**
 * JAVASYSWEB 507
 *
 * Consulta estadísticas de movimientos
 * mediante un procedimiento almacenado.
 */
public class ResumenMovimientosDAO {

    // ==========================================
    // 1. CONSULTAR RESUMEN GENERAL
    // ==========================================

    public ResumenMovimientos obtenerResumen()
            throws SQLException {

        return obtenerResumen(
                null,
                null,
                null,
                null
        );
    }

    // ==========================================
    // 2. CONSULTAR RESUMEN CON FILTROS
    // ==========================================

    public ResumenMovimientos obtenerResumen(
            LocalDate fechaInicio,
            LocalDate fechaFin,
            Integer idProducto,
            String tipoMovimiento
    ) throws SQLException {

        // Validar fechas.
        if (fechaInicio != null
                && fechaFin != null
                && fechaInicio.isAfter(fechaFin)) {

            throw new IllegalArgumentException(
                    "La fecha inicial no puede superar la final."
            );
        }

        // Validar producto.
        if (idProducto != null && idProducto <= 0) {

            throw new IllegalArgumentException(
                    "El identificador del producto no es válido."
            );
        }

        // Normalizar tipo de movimiento.
        String tipo = null;

        if (tipoMovimiento != null
                && !tipoMovimiento.isBlank()) {

            tipo = tipoMovimiento
                    .trim()
                    .toUpperCase(Locale.ROOT);

            if (!tipo.equals("ENTRADA")
                    && !tipo.equals("SALIDA")) {

                throw new IllegalArgumentException(
                        "El tipo debe ser ENTRADA o SALIDA."
                );
            }
        }

        // Procedimiento almacenado de SQL Server.
        String sql =
                "{call dbo.sp_MovimientoInventario_Resumen("
                        + "?, ?, ?, ?)}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql)
        ) {

            // ==================================
            // FECHA INICIAL
            // ==================================

            if (fechaInicio == null) {

                sentencia.setNull(1, Types.DATE);

            } else {

                sentencia.setDate(
                        1,
                        Date.valueOf(fechaInicio)
                );
            }

            // ==================================
            // FECHA FINAL
            // ==================================

            if (fechaFin == null) {

                sentencia.setNull(2, Types.DATE);

            } else {

                sentencia.setDate(
                        2,
                        Date.valueOf(fechaFin)
                );
            }

            // ==================================
            // PRODUCTO
            // ==================================

            if (idProducto == null) {

                sentencia.setNull(3, Types.INTEGER);

            } else {

                sentencia.setInt(3, idProducto);
            }

            // ==================================
            // TIPO DE MOVIMIENTO
            // ==================================

            if (tipo == null) {

                sentencia.setNull(4, Types.VARCHAR);

            } else {

                sentencia.setString(4, tipo);
            }

            // ==================================
            // OBTENER ESTADÍSTICAS
            // ==================================

            try (
                    ResultSet resultado =
                            sentencia.executeQuery()
            ) {

                if (!resultado.next()) {

                    throw new SQLException(
                            "No se recibió el resumen estadístico."
                    );
                }

                int totalMovimientos =
                        resultado.getInt("TotalMovimientos");

                int totalEntradas =
                        resultado.getInt("TotalEntradas");

                int totalSalidas =
                        resultado.getInt("TotalSalidas");

                int productosAfectados =
                        resultado.getInt("ProductosAfectados");

                Timestamp fecha =
                        resultado.getTimestamp("UltimoMovimiento");

                LocalDateTime ultimoMovimiento =
                        fecha == null
                                ? null
                                : fecha.toLocalDateTime();

                return new ResumenMovimientos(
                        totalMovimientos,
                        totalEntradas,
                        totalSalidas,
                        productosAfectados,
                        ultimoMovimiento
                );
            }
        }
    }
}
