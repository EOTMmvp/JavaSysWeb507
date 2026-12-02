
package com.sysventas.javasysweb_.model;

import java.math.BigDecimal;

/**
 * Representa los indicadores generales
 * del sistema JavaSysWeb 507.
 *
 * Sus valores provienen de SQL Server.
 */
public class ResumenDashboard {

    // =====================================
    // ATRIBUTOS PRIVADOS
    // =====================================

    private int productosActivos;
    private int productosStockBajo;
    private int categoriasActivas;
    private int unidadesActivas;
    private int metodosPagoActivos;

    private BigDecimal valorInventarioCosto;

    // =====================================
    // CONSTRUCTOR VACÍO
    // =====================================

    public ResumenDashboard() {
        this.valorInventarioCosto =
                BigDecimal.ZERO;
    }

    // =====================================
    // CONSTRUCTOR COMPLETO
    // =====================================

    public ResumenDashboard(
            int productosActivos,
            int productosStockBajo,
            int categoriasActivas,
            int unidadesActivas,
            int metodosPagoActivos,
            BigDecimal valorInventarioCosto) {

        this.productosActivos = productosActivos;

        this.productosStockBajo =
                productosStockBajo;

        this.categoriasActivas =
                categoriasActivas;

        this.unidadesActivas =
                unidadesActivas;

        this.metodosPagoActivos =
                metodosPagoActivos;

        this.valorInventarioCosto =
                valorInventarioCosto == null
                        ? BigDecimal.ZERO
                        : valorInventarioCosto;
    }

    // =====================================
    // GETTERS Y SETTERS
    // =====================================

    public int getProductosActivos() {
        return productosActivos;
    }

    public void setProductosActivos(
            int productosActivos) {

        this.productosActivos = productosActivos;
    }

    public int getProductosStockBajo() {
        return productosStockBajo;
    }

    public void setProductosStockBajo(
            int productosStockBajo) {

        this.productosStockBajo =
                productosStockBajo;
    }

    public int getCategoriasActivas() {
        return categoriasActivas;
    }

    public void setCategoriasActivas(
            int categoriasActivas) {

        this.categoriasActivas =
                categoriasActivas;
    }

    public int getUnidadesActivas() {
        return unidadesActivas;
    }

    public void setUnidadesActivas(
            int unidadesActivas) {

        this.unidadesActivas =
                unidadesActivas;
    }

    public int getMetodosPagoActivos() {
        return metodosPagoActivos;
    }

    public void setMetodosPagoActivos(
            int metodosPagoActivos) {

        this.metodosPagoActivos =
                metodosPagoActivos;
    }

    public BigDecimal getValorInventarioCosto() {
        return valorInventarioCosto;
    }

    public void setValorInventarioCosto(
            BigDecimal valorInventarioCosto) {

        this.valorInventarioCosto =
                valorInventarioCosto == null
                        ? BigDecimal.ZERO
                        : valorInventarioCosto;
    }
}
