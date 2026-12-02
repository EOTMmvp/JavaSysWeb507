
package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionDB;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Types;
import java.util.Locale;
import java.util.Set;

/**
 * JAVASYSWEB 507
 *
 * DAO para registrar mermas y pérdidas.
 *
 * Utiliza el procedimiento:
 * dbo.sp_Merma_Registrar
 *
 * El procedimiento registra una SALIDA en el
 * historial existente de movimientos de inventario.
 */
public class MermaDAO {

    private static final String PROCEDIMIENTO =
            "{call dbo.sp_Merma_Registrar(?, ?, ?, ?, ?)}";

    private static final BigDecimal CANTIDAD_MAXIMA =
            new BigDecimal("999999999.999");

    private static final Set<String> MOTIVOS_VALIDOS =
            Set.of(
                    "ROTURA",
                    "VENCIMIENTO",
                    "DETERIORO",
                    "PERDIDA",
                    "OTRO"
            );

    /**
     * Registra una merma de inventario.
     *
     * @param idProducto Producto afectado.
     * @param idUsuario Usuario autenticado.
     * @param motivo Motivo de la merma.
     * @param cantidad Cantidad que se descontará.
     * @param detalle Explicación adicional.
     *
     * @throws IllegalArgumentException Datos inválidos.
     * @throws SQLException Error de SQL Server.
     */
    public void registrar(
            int idProducto,
            int idUsuario,
            String motivo,
            BigDecimal cantidad,
            String detalle
    ) throws SQLException {

        // ========================================
        // 1. VALIDAR IDENTIFICADORES
        // ========================================

        if (idProducto <= 0 || idUsuario <= 0) {
            throw new IllegalArgumentException(
                    "El producto o usuario no es válido."
            );
        }

        // ========================================
        // 2. VALIDAR CANTIDAD
        // ========================================

        if (cantidad == null ||
                cantidad.compareTo(BigDecimal.ZERO) <= 0 ||
                cantidad.compareTo(CANTIDAD_MAXIMA) > 0 ||
                cantidad.scale() > 3) {

            throw new IllegalArgumentException(
                    "La cantidad debe ser positiva " +
                            "y tener como máximo tres decimales."
            );
        }

        // ========================================
        // 3. NORMALIZAR MOTIVO
        // ========================================

        String motivoNormalizado =
                motivo == null
                        ? ""
                        : motivo.trim().toUpperCase(Locale.ROOT);

        if (!MOTIVOS_VALIDOS.contains(motivoNormalizado)) {
            throw new IllegalArgumentException(
                    "Selecciona un motivo válido."
            );
        }

        // ========================================
        // 4. VALIDAR DETALLE
        // ========================================

        String detalleNormalizado =
                detalle == null ? "" : detalle.trim();

        if (detalleNormalizado.length() > 180) {
            throw new IllegalArgumentException(
                    "El detalle no puede superar 180 caracteres."
            );
        }

        if ("OTRO".equals(motivoNormalizado)
                && detalleNormalizado.isBlank()) {

            throw new IllegalArgumentException(
                    "Debes explicar el motivo de la merma."
            );
        }

        // ========================================
        // 5. EJECUTAR PROCEDIMIENTO ALMACENADO
        // ========================================

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(PROCEDIMIENTO)
        ) {

            sentencia.setInt(1, idProducto);
            sentencia.setInt(2, idUsuario);
            sentencia.setString(3, motivoNormalizado);
            sentencia.setBigDecimal(4, cantidad);

            if (detalleNormalizado.isBlank()) {
                sentencia.setNull(5, Types.NVARCHAR);
            } else {
                sentencia.setString(5, detalleNormalizado);
            }

            // Ejecuta el procedimiento de merma.
            // SQL Server controla el descuento de stock.
            sentencia.execute();

            // Consumir los resultados para detectar
            // posibles errores del procedimiento anidado.
            while (true) {

                if (sentencia.getResultSet() != null) {
                    try (var resultado =
                                 sentencia.getResultSet()) {
                        while (resultado.next()) {
                            // No necesitamos los datos
                            // devueltos por el procedimiento.
                        }
                    }
                }

                if (!sentencia.getMoreResults()
                        && sentencia.getUpdateCount() == -1) {
                    break;
                }
            }
        }
    }
}
