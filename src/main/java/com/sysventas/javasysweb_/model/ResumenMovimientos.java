
package com.sysventas.javasysweb_.model;

import java.time.LocalDateTime;

/**
 * Resumen estadístico del historial de inventario.
 */
public class ResumenMovimientos {

    private final int totalMovimientos;
    private final int totalEntradas;
    private final int totalSalidas;
    private final int productosAfectados;
    private final LocalDateTime ultimoMovimiento;

    public ResumenMovimientos(
            int totalMovimientos,
            int totalEntradas,
            int totalSalidas,
            int productosAfectados,
            LocalDateTime ultimoMovimiento
    ) {
        this.totalMovimientos = totalMovimientos;
        this.totalEntradas = totalEntradas;
        this.totalSalidas = totalSalidas;
        this.productosAfectados = productosAfectados;
        this.ultimoMovimiento = ultimoMovimiento;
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

    public int getProductosAfectados() {
        return productosAfectados;
    }

    public LocalDateTime getUltimoMovimiento() {
        return ultimoMovimiento;
    }
}
