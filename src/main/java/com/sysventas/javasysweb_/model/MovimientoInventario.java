
package com.sysventas.javasysweb_.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * JAVASYSWEB 507
 *
 * Modelo de movimientos de inventario.
 *
 * Registra entradas y salidas de productos,
 * las existencias anteriores y posteriores,
 * el usuario y la fecha del movimiento.
 */
public class MovimientoInventario {

    private int idMovimiento;
    private int idProducto;
    private int idUsuario;

    private String codigoProducto;
    private String nombreProducto;
    private String nombreUsuario;

    private String tipoMovimiento;

    private BigDecimal cantidad;
    private BigDecimal stockAnterior;
    private BigDecimal stockPosterior;

    private String observacion;
    private LocalDateTime fechaMovimiento;

    // =========================================
    // CONSTRUCTOR VACÍO
    // =========================================

    public MovimientoInventario() {
    }

    // =========================================
    // GETTERS Y SETTERS
    // =========================================

    public int getIdMovimiento() {
        return idMovimiento;
    }

    public void setIdMovimiento(int idMovimiento) {
        this.idMovimiento = idMovimiento;
    }

    public int getIdProducto() {
        return idProducto;
    }

    public void setIdProducto(int idProducto) {
        this.idProducto = idProducto;
    }

    public int getIdUsuario() {
        return idUsuario;
    }

    public void setIdUsuario(int idUsuario) {
        this.idUsuario = idUsuario;
    }

    public String getCodigoProducto() {
        return codigoProducto;
    }

    public void setCodigoProducto(String codigoProducto) {
        this.codigoProducto = codigoProducto;
    }

    public String getNombreProducto() {
        return nombreProducto;
    }

    public void setNombreProducto(String nombreProducto) {
        this.nombreProducto = nombreProducto;
    }

    public String getNombreUsuario() {
        return nombreUsuario;
    }

    public void setNombreUsuario(String nombreUsuario) {
        this.nombreUsuario = nombreUsuario;
    }

    public String getTipoMovimiento() {
        return tipoMovimiento;
    }

    public void setTipoMovimiento(String tipoMovimiento) {
        this.tipoMovimiento = tipoMovimiento;
    }

    public BigDecimal getCantidad() {
        return cantidad;
    }

    public void setCantidad(BigDecimal cantidad) {
        this.cantidad = cantidad;
    }

    public BigDecimal getStockAnterior() {
        return stockAnterior;
    }

    public void setStockAnterior(BigDecimal stockAnterior) {
        this.stockAnterior = stockAnterior;
    }

    public BigDecimal getStockPosterior() {
        return stockPosterior;
    }

    public void setStockPosterior(BigDecimal stockPosterior) {
        this.stockPosterior = stockPosterior;
    }

    public String getObservacion() {
        return observacion;
    }

    public void setObservacion(String observacion) {
        this.observacion = observacion;
    }

    public LocalDateTime getFechaMovimiento() {
        return fechaMovimiento;
    }

    public void setFechaMovimiento(
            LocalDateTime fechaMovimiento) {
        this.fechaMovimiento = fechaMovimiento;
    }

    // =========================================
    // MÉTODOS DE NEGOCIO
    // =========================================

    public boolean esEntrada() {
        return "ENTRADA".equals(tipoMovimiento);
    }

    public boolean esSalida() {
        return "SALIDA".equals(tipoMovimiento);
    }
}
