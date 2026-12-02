
package com.sysventas.javasysweb_.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * JAVASYSWEB 507
 * Modelo para el reporte economico de mermas.
 */
public class ReporteMerma {

    private final int idMovimiento;
    private final LocalDateTime fechaMovimiento;
    private final int idProducto;
    private final String codigo;
    private final String nombreProducto;
    private final int idUsuario;
    private final String motivo;
    private final BigDecimal cantidad;
    private final BigDecimal stockAnterior;
    private final BigDecimal stockPosterior;
    private final BigDecimal precioCompraActual;
    private final BigDecimal costoEstimadoActual;
    private final String detalle;

    public ReporteMerma(
            int idMovimiento,
            LocalDateTime fechaMovimiento,
            int idProducto,
            String codigo,
            String nombreProducto,
            int idUsuario,
            String motivo,
            BigDecimal cantidad,
            BigDecimal stockAnterior,
            BigDecimal stockPosterior,
            BigDecimal precioCompraActual,
            BigDecimal costoEstimadoActual,
            String detalle
    ) {
        this.idMovimiento = idMovimiento;
        this.fechaMovimiento = fechaMovimiento;
        this.idProducto = idProducto;
        this.codigo = codigo;
        this.nombreProducto = nombreProducto;
        this.idUsuario = idUsuario;
        this.motivo = motivo;
        this.cantidad = cantidad;
        this.stockAnterior = stockAnterior;
        this.stockPosterior = stockPosterior;
        this.precioCompraActual = precioCompraActual;
        this.costoEstimadoActual = costoEstimadoActual;
        this.detalle = detalle;
    }

    public int getIdMovimiento() {
        return idMovimiento;
    }

    public LocalDateTime getFechaMovimiento() {
        return fechaMovimiento;
    }

    public int getIdProducto() {
        return idProducto;
    }

    public String getCodigo() {
        return codigo;
    }

    public String getNombreProducto() {
        return nombreProducto;
    }

    public int getIdUsuario() {
        return idUsuario;
    }

    public String getMotivo() {
        return motivo;
    }

    public BigDecimal getCantidad() {
        return cantidad;
    }

    public BigDecimal getStockAnterior() {
        return stockAnterior;
    }

    public BigDecimal getStockPosterior() {
        return stockPosterior;
    }

    public BigDecimal getPrecioCompraActual() {
        return precioCompraActual;
    }

    public BigDecimal getCostoEstimadoActual() {
        return costoEstimadoActual;
    }

    public String getDetalle() {
        return detalle;
    }
}
