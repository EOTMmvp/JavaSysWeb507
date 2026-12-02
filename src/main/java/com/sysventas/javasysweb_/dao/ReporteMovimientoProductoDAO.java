
package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionDB;
import com.sysventas.javasysweb_.model.ReporteMovimientoProducto;

import java.math.BigDecimal;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.Date;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;

import java.time.LocalDate;
import java.time.LocalDateTime;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/**
 * JAVASYSWEB 507
 *
 * Acceso al reporte de movimientos agrupados
 * por producto desde SQL Server.
 */
public class ReporteMovimientoProductoDAO {

    private static final String PROCEDIMIENTO =
            "{call dbo.sp_MovimientoInventario_ReporteProductos(?, ?, ?, ?)}";

    // ==========================================
    // CONSULTAR TODOS LOS PRODUCTOS
    // ==========================================

    public List<ReporteMovimientoProducto> listar()
            throws SQLException {

        return listar(null, null, null, null);
    }

    // ==========================================
    // CONSULTAR REPORTE CON FILTROS
    // ==========================================

    public List<ReporteMovimientoProducto> listar(
            LocalDate fechaInicio,
            LocalDate fechaFin,
            Integer idProducto,
            String tipoMovimiento
    ) throws SQLException {

        validarFiltros(
                fechaInicio,
                fechaFin,
                idProducto,
                tipoMovimiento
        );

        String tipo = normalizarTipo(tipoMovimiento);

        List<ReporteMovimientoProducto> reportes =
                new ArrayList<>();

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(PROCEDIMIENTO)
        ) {

            // FECHA INICIAL
            if (fechaInicio == null) {
                sentencia.setNull(1, Types.DATE);
            } else {
                sentencia.setDate(
                        1,
                        Date.valueOf(fechaInicio)
                );
            }

            // FECHA FINAL
            if (fechaFin == null) {
                sentencia.setNull(2, Types.DATE);
            } else {
                sentencia.setDate(
                        2,
                        Date.valueOf(fechaFin)
                );
            }

            // PRODUCTO
            if (idProducto == null) {
                sentencia.setNull(3, Types.INTEGER);
            } else {
                sentencia.setInt(3, idProducto);
            }

            // TIPO DE MOVIMIENTO
            if (tipo == null) {
                sentencia.setNull(4, Types.VARCHAR);
            } else {
                sentencia.setString(4, tipo);
            }

            // EJECUTAR EL PROCEDIMIENTO
            try (
                    ResultSet resultado =
                            sentencia.executeQuery()
            ) {

                while (resultado.next()) {

                    reportes.add(
                            convertirReporte(resultado)
                    );
                }
            }
        }

        return reportes;
    }

    // ==========================================
    // CONVERTIR UNA FILA SQL A MODELO JAVA
    // ==========================================

    private ReporteMovimientoProducto convertirReporte(
            ResultSet resultado
    ) throws SQLException {

        int idProducto =
                resultado.getInt("IdProducto");

        String codigo =
                resultado.getString("Codigo");

        String nombreProducto =
                resultado.getString("NombreProducto");

        int totalMovimientos =
                resultado.getInt("TotalMovimientos");

        int totalEntradas =
                resultado.getInt("TotalEntradas");

        int totalSalidas =
                resultado.getInt("TotalSalidas");

        BigDecimal cantidadEntradas =
                resultado.getBigDecimal("CantidadEntradas");

        BigDecimal cantidadSalidas =
                resultado.getBigDecimal("CantidadSalidas");

        Timestamp fecha =
                resultado.getTimestamp("UltimoMovimiento");

        LocalDateTime ultimoMovimiento =
                fecha == null
                        ? null
                        : fecha.toLocalDateTime();

        return new ReporteMovimientoProducto(
                idProducto,
                codigo,
                nombreProducto,
                totalMovimientos,
                totalEntradas,
                totalSalidas,
                cantidadEntradas,
                cantidadSalidas,
                ultimoMovimiento
        );
    }

    // ==========================================
    // VALIDAR FILTROS
    // ==========================================

    private void validarFiltros(
            LocalDate fechaInicio,
            LocalDate fechaFin,
            Integer idProducto,
            String tipoMovimiento
    ) {

        if (fechaInicio != null
                && fechaFin != null
                && fechaInicio.isAfter(fechaFin)) {

            throw new IllegalArgumentException(
                    "La fecha inicial no puede superar la final."
            );
        }

        if (idProducto != null && idProducto <= 0) {

            throw new IllegalArgumentException(
                    "El identificador del producto debe ser positivo."
            );
        }

        normalizarTipo(tipoMovimiento);
    }

    // ==========================================
    // NORMALIZAR EL TIPO DE MOVIMIENTO
    // ==========================================

    private String normalizarTipo(String valor) {

        if (valor == null || valor.isBlank()) {
            return null;
        }

        String tipo =
                valor.trim().toUpperCase(Locale.ROOT);

        if (!"ENTRADA".equals(tipo)
                && !"SALIDA".equals(tipo)) {

            throw new IllegalArgumentException(
                    "El tipo de movimiento debe ser ENTRADA o SALIDA."
            );
        }

        return tipo;
    }
}
