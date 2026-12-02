
package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionDB;
import com.sysventas.javasysweb_.model.MovimientoInventario;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.Date;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/**
 * JAVASYSWEB 507
 *
 * DAO para registrar y consultar movimientos
 * de inventario mediante SQL Server.
 *
 * Incluye filtros opcionales por:
 * - Fecha inicial
 * - Fecha final
 * - Producto
 * - Tipo de movimiento
 */
public class MovimientoInventarioDAO {

    private static final BigDecimal MAX_CANTIDAD =
            new BigDecimal("999999999.999");

    // ==========================================
    // 1. REGISTRAR MOVIMIENTO
    // ==========================================

    public MovimientoInventario registrar(
            int idProducto,
            int idUsuario,
            String tipoMovimiento,
            BigDecimal cantidad,
            String observacion
    ) throws SQLException {

        if (idProducto <= 0 || idUsuario <= 0) {
            throw new IllegalArgumentException(
                    "El producto y el usuario son obligatorios."
            );
        }

        String tipo = normalizarTipo(tipoMovimiento);

        if (tipo == null) {
            throw new IllegalArgumentException(
                    "Selecciona ENTRADA o SALIDA."
            );
        }

        if (cantidad == null
                || cantidad.compareTo(BigDecimal.ZERO) <= 0
                || cantidad.compareTo(MAX_CANTIDAD) > 0
                || cantidad.scale() > 3) {

            throw new IllegalArgumentException(
                    "La cantidad debe ser positiva, "
                            + "estar dentro del rango permitido "
                            + "y tener máximo tres decimales."
            );
        }

        String nota = observacion == null
                ? null
                : observacion.trim();

        if (nota != null && nota.length() > 250) {
            throw new IllegalArgumentException(
                    "La observación no puede superar "
                            + "250 caracteres."
            );
        }

        String sql =
                "{call dbo.sp_MovimientoInventario_Registrar("
                        + "?, ?, ?, ?, ?)}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql)
        ) {

            sentencia.setInt(1, idProducto);
            sentencia.setInt(2, idUsuario);
            sentencia.setString(3, tipo);
            sentencia.setBigDecimal(4, cantidad);

            sentencia.setString(
                    5,
                    nota == null || nota.isBlank()
                            ? null
                            : nota
            );

            try (
                    ResultSet resultado =
                            sentencia.executeQuery()
            ) {

                if (resultado.next()) {

                    MovimientoInventario movimiento =
                            new MovimientoInventario();

                    movimiento.setIdMovimiento(
                            resultado.getInt("IdMovimiento")
                    );

                    movimiento.setIdProducto(
                            resultado.getInt("IdProducto")
                    );

                    movimiento.setIdUsuario(idUsuario);

                    movimiento.setTipoMovimiento(
                            resultado.getString("TipoMovimiento")
                    );

                    movimiento.setCantidad(
                            resultado.getBigDecimal("Cantidad")
                    );

                    movimiento.setStockAnterior(
                            resultado.getBigDecimal("StockAnterior")
                    );

                    movimiento.setStockPosterior(
                            resultado.getBigDecimal("StockPosterior")
                    );

                    movimiento.setObservacion(nota);

                    return movimiento;
                }
            }
        }

        throw new SQLException(
                "No se recibió la confirmación del movimiento."
        );
    }

    // ==========================================
    // 2. LISTAR TODOS LOS MOVIMIENTOS
    // ==========================================

    public List<MovimientoInventario> listar()
            throws SQLException {

        return listar(
                null,
                null,
                null,
                null
        );
    }

    // ==========================================
    // 3. LISTAR CON FILTROS AVANZADOS
    // ==========================================

    public List<MovimientoInventario> listar(
            LocalDate fechaInicio,
            LocalDate fechaFin,
            Integer idProducto,
            String tipoMovimiento
    ) throws SQLException {

        if (fechaInicio != null
                && fechaFin != null
                && fechaInicio.isAfter(fechaFin)) {

            throw new IllegalArgumentException(
                    "La fecha inicial no puede "
                            + "ser posterior a la fecha final."
            );
        }

        if (idProducto != null && idProducto <= 0) {
            throw new IllegalArgumentException(
                    "El identificador del producto no es válido."
            );
        }

        String tipo = null;

        if (tipoMovimiento != null
                && !tipoMovimiento.isBlank()) {

            tipo = normalizarTipo(tipoMovimiento);

            if (tipo == null) {
                throw new IllegalArgumentException(
                        "El tipo debe ser ENTRADA o SALIDA."
                );
            }
        }

        List<MovimientoInventario> movimientos =
                new ArrayList<>();

        String sql =
                "{call dbo.sp_MovimientoInventario_Listar("
                        + "?, ?, ?, ?)}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql)
        ) {

            // Fecha inicial
            if (fechaInicio == null) {
                sentencia.setNull(1, Types.DATE);
            } else {
                sentencia.setDate(
                        1,
                        Date.valueOf(fechaInicio)
                );
            }

            // Fecha final
            if (fechaFin == null) {
                sentencia.setNull(2, Types.DATE);
            } else {
                sentencia.setDate(
                        2,
                        Date.valueOf(fechaFin)
                );
            }

            // Producto
            if (idProducto == null) {
                sentencia.setNull(3, Types.INTEGER);
            } else {
                sentencia.setInt(3, idProducto);
            }

            // Tipo de movimiento
            if (tipo == null) {
                sentencia.setNull(4, Types.VARCHAR);
            } else {
                sentencia.setString(4, tipo);
            }

            try (
                    ResultSet resultado =
                            sentencia.executeQuery()
            ) {

                while (resultado.next()) {

                    movimientos.add(
                            convertirMovimiento(resultado)
                    );
                }
            }
        }

        return movimientos;
    }

    // ==========================================
    // 4. NORMALIZAR ENTRADA O SALIDA
    // ==========================================

    private String normalizarTipo(String tipoMovimiento) {

        if (tipoMovimiento == null) {
            return null;
        }

        String tipo = tipoMovimiento
                .trim()
                .toUpperCase(Locale.ROOT);

        if (tipo.equals("ENTRADA")
                || tipo.equals("SALIDA")) {

            return tipo;
        }

        return null;
    }

    // ==========================================
    // 5. CONVERTIR RESULTADO SQL A MODELO
    // ==========================================

    private MovimientoInventario convertirMovimiento(
            ResultSet resultado
    ) throws SQLException {

        MovimientoInventario movimiento =
                new MovimientoInventario();

        movimiento.setIdMovimiento(
                resultado.getInt("IdMovimiento")
        );

        movimiento.setIdProducto(
                resultado.getInt("IdProducto")
        );

        movimiento.setCodigoProducto(
                resultado.getString("CodigoProducto")
        );

        movimiento.setNombreProducto(
                resultado.getString("NombreProducto")
        );

        movimiento.setIdUsuario(
                resultado.getInt("IdUsuario")
        );

        movimiento.setNombreUsuario(
                resultado.getString("NombreUsuario")
        );

        movimiento.setTipoMovimiento(
                resultado.getString("TipoMovimiento")
        );

        movimiento.setCantidad(
                resultado.getBigDecimal("Cantidad")
        );

        movimiento.setStockAnterior(
                resultado.getBigDecimal("StockAnterior")
        );

        movimiento.setStockPosterior(
                resultado.getBigDecimal("StockPosterior")
        );

        movimiento.setObservacion(
                resultado.getString("Observacion")
        );

        Timestamp fecha =
                resultado.getTimestamp("FechaMovimiento");

        if (fecha != null) {

            movimiento.setFechaMovimiento(
                    fecha.toLocalDateTime()
            );
        }

        return movimiento;
    }
}

