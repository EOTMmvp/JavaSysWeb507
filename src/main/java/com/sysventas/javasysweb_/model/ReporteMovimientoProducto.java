
package com.sysventas.javasysweb_.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * JAVASYSWEB 507
 * Modelo del reporte estadistico por producto.
 */
public class ReporteMovimientoProducto {

    private final int idProducto;
    private final String codigo;
    private final String nombreProducto;

    private final int totalMovimientos;
    private final int totalEntradas;
    private final int totalSalidas;

    private final BigDecimal cantidadEntradas;
    private final BigDecimal cantidadSalidas;

    private final LocalDateTime ultimoMovimiento;

    public ReporteMovimientoProducto(
            int idProducto,
            String codigo,
            String nombreProducto,
            int totalMovimientos,
            int totalEntradas,
            int totalSalidas,
            BigDecimal cantidadEntradas,
            BigDecimal cantidadSalidas,
            LocalDateTime ultimoMovimiento
    ) {
        this.idProducto = idProducto;
        this.codigo = codigo;
        this.nombreProducto = nombreProducto;
        this.totalMovimientos = totalMovimientos;
        this.totalEntradas = totalEntradas;
        this.totalSalidas = totalSalidas;
        this.cantidadEntradas = cantidadEntradas;
        this.cantidadSalidas = cantidadSalidas;
        this.ultimoMovimiento = ultimoMovimiento;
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

    public int getTotalMovimientos() {
        return totalMovimientos;
    }

    public int getTotalEntradas() {
        return totalEntradas;
    }

    public int getTotalSalidas() {
        return totalSalidas;
    }

    public BigDecimal getCantidadEntradas() {
        return cantidadEntradas;
    }

    public BigDecimal getCantidadSalidas() {
        return cantidadSalidas;
    }

    public LocalDateTime getUltimoMovimiento() {
        return ultimoMovimiento;
    }

    /**
     * Diferencia de cantidades del mismo producto.
     * No representa necesariamente el stock actual.
     */
    public BigDecimal getBalanceMovimientos() {
        return cantidadEntradas.subtract(cantidadSalidas);
    }
}
