
package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionDB;
import com.sysventas.javasysweb_.model.ReporteMerma;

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
import java.util.Set;

/**
 * JAVASYSWEB 507
 *
 * Consulta reportes economicos de mermas
 * mediante dbo.sp_Merma_Reporte.
 *
 * No modifica las existencias.
 */
public class ReporteMermaDAO {

    private static final String PROCEDIMIENTO =
            "{call dbo.sp_Merma_Reporte(?, ?, ?)}";

    private static final Set<String> MOTIVOS_VALIDOS =
            Set.of(
                    "ROTURA",
                    "VENCIMIENTO",
                    "DETERIORO",
                    "PERDIDA",
                    "OTRO"
            );

    /**
     * Consulta todas las mermas, sin filtros.
     */
    public List<ReporteMerma> listar()
            throws SQLException {

        return listar(null, null, null);
    }

    /**
     * Consulta mermas por fechas y motivo.
     *
     * Las fechas son inclusivas.
     * Los filtros nulos se ignoran.
     */
    public List<ReporteMerma> listar(
            LocalDate fechaInicio,
            LocalDate fechaFin,
            String motivo
    ) throws SQLException {

        if (fechaInicio != null &&
                fechaFin != null &&
                fechaInicio.isAfter(fechaFin)) {

            throw new IllegalArgumentException(
                    "La fecha inicial no puede superar " +
                            "la fecha final."
            );
        }

        String motivoNormalizado =
                motivo == null
                        ? ""
                        : motivo.trim().toUpperCase(Locale.ROOT);

        if (!motivoNormalizado.isEmpty() &&
                !MOTIVOS_VALIDOS.contains(motivoNormalizado)) {

            throw new IllegalArgumentException(
                    "El motivo seleccionado no es valido."
            );
        }

        List<ReporteMerma> reporte =
                new ArrayList<>();

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(PROCEDIMIENTO)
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

            // Motivo

            if (motivoNormalizado.isEmpty()) {
                sentencia.setNull(3, Types.NVARCHAR);
            } else {
                sentencia.setString(
                        3,
                        motivoNormalizado
                );
            }

            // Ejecutar procedimiento

            try (
                    ResultSet resultados =
                            sentencia.executeQuery()
            ) {

                while (resultados.next()) {

                    Timestamp fechaSQL =
                            resultados.getTimestamp(
                                    "FechaMovimiento"
                            );

                    LocalDateTime fechaMovimiento =
                            fechaSQL == null
                                    ? null
                                    : fechaSQL.toLocalDateTime();

                    ReporteMerma merma =
                            new ReporteMerma(

                                    resultados.getInt(
                                            "IdMovimiento"
                                    ),

                                    fechaMovimiento,

                                    resultados.getInt(
                                            "IdProducto"
                                    ),

                                    resultados.getString(
                                            "Codigo"
                                    ),

                                    resultados.getString(
                                            "NombreProducto"
                                    ),

                                    resultados.getInt(
                                            "IdUsuario"
                                    ),

                                    resultados.getString(
                                            "Motivo"
                                    ),

                                    resultados.getBigDecimal(
                                            "Cantidad"
                                    ),

                                    resultados.getBigDecimal(
                                            "StockAnterior"
                                    ),

                                    resultados.getBigDecimal(
                                            "StockPosterior"
                                    ),

                                    resultados.getBigDecimal(
                                            "PrecioCompraActual"
                                    ),

                                    resultados.getBigDecimal(
                                            "CostoEstimadoActual"
                                    ),

                                    resultados.getString(
                                            "Detalle"
                                    )
                            );

                    reporte.add(merma);
                }
            }
        }

        return reporte;
    }
}
