
package com.sysventas.javasysweb_.model;

import java.math.BigDecimal;

/**
 * Modelo de Producto.
 *
 * Representa los productos registrados
 * en la base de datos JavaVentasDB.
 *
 * Incluye el stock mínimo configurable.
 */
public class Producto {

    // ==========================================
    // ATRIBUTOS PRIVADOS
    // ==========================================

    private int idProducto;
    private int idCategoria;

    private String nombreCategoria;
    private String codigo;
    private String descripcion;

    private BigDecimal precioCompra;
    private BigDecimal precioVenta;
    private BigDecimal cantidad;

    // NUEVO CAMPO
    private BigDecimal stockMinimo = BigDecimal.TEN;

    private boolean activo;

    // ==========================================
    // CONSTRUCTOR VACÍO
    // ==========================================

    public Producto() {

        this.precioCompra = BigDecimal.ZERO;
        this.precioVenta = BigDecimal.ZERO;
        this.cantidad = BigDecimal.ZERO;
        this.stockMinimo = BigDecimal.TEN;
        this.activo = true;
    }

    // ==========================================
    // CONSTRUCTOR ORIGINAL
    // SE CONSERVA PARA NO ROMPER EL CRUD
    // ==========================================

    public Producto(
            int idProducto,
            int idCategoria,
            String nombreCategoria,
            String codigo,
            String descripcion,
            BigDecimal precioCompra,
            BigDecimal precioVenta,
            BigDecimal cantidad,
            boolean activo) {

        this.idProducto = idProducto;
        this.idCategoria = idCategoria;

        this.nombreCategoria = nombreCategoria;
        this.codigo = codigo;
        this.descripcion = descripcion;

        this.precioCompra = precioCompra;
        this.precioVenta = precioVenta;
        this.cantidad = cantidad;

        this.stockMinimo = BigDecimal.TEN;

        this.activo = activo;
    }

    // ==========================================
    // NUEVO CONSTRUCTOR CON STOCK MÍNIMO
    // SOBRECARGA DE CONSTRUCTORES
    // ==========================================

    public Producto(
            int idProducto,
            int idCategoria,
            String nombreCategoria,
            String codigo,
            String descripcion,
            BigDecimal precioCompra,
            BigDecimal precioVenta,
            BigDecimal cantidad,
            boolean activo,
            BigDecimal stockMinimo) {

        this(
                idProducto,
                idCategoria,
                nombreCategoria,
                codigo,
                descripcion,
                precioCompra,
                precioVenta,
                cantidad,
                activo
        );

        setStockMinimo(stockMinimo);
    }

    // ==========================================
    // GETTERS Y SETTERS
    // ==========================================

    // ID DEL PRODUCTO

    public int getIdProducto() {
        return idProducto;
    }

    public void setIdProducto(int idProducto) {
        this.idProducto = idProducto;
    }

    // ID DE CATEGORÍA

    public int getIdCategoria() {
        return idCategoria;
    }

    public void setIdCategoria(int idCategoria) {
        this.idCategoria = idCategoria;
    }

    // NOMBRE DE CATEGORÍA

    public String getNombreCategoria() {
        return nombreCategoria;
    }

    public void setNombreCategoria(String nombreCategoria) {
        this.nombreCategoria = nombreCategoria;
    }

    // CÓDIGO DEL PRODUCTO

    public String getCodigo() {
        return codigo;
    }

    public void setCodigo(String codigo) {
        this.codigo = codigo;
    }

    // DESCRIPCIÓN

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        this.descripcion = descripcion;
    }

    // PRECIO DE COMPRA

    public BigDecimal getPrecioCompra() {
        return precioCompra;
    }

    public void setPrecioCompra(BigDecimal precioCompra) {
        this.precioCompra = precioCompra;
    }

    // PRECIO DE VENTA

    public BigDecimal getPrecioVenta() {
        return precioVenta;
    }

    public void setPrecioVenta(BigDecimal precioVenta) {
        this.precioVenta = precioVenta;
    }

    // CANTIDAD DISPONIBLE

    public BigDecimal getCantidad() {
        return cantidad;
    }

    public void setCantidad(BigDecimal cantidad) {
        this.cantidad = cantidad;
    }

    // ==========================================
    // STOCK MÍNIMO
    // ==========================================

    public BigDecimal getStockMinimo() {
        return stockMinimo;
    }

    public void setStockMinimo(BigDecimal stockMinimo) {

        if (stockMinimo == null) {
            throw new IllegalArgumentException(
                    "El stock mínimo es obligatorio."
            );
        }

        if (stockMinimo.compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException(
                    "El stock mínimo no puede ser negativo."
            );
        }

        this.stockMinimo = stockMinimo;
    }

    // ==========================================
    // ESTADO DEL PRODUCTO
    // ==========================================

    public boolean isActivo() {
        return activo;
    }

    public void setActivo(boolean activo) {
        this.activo = activo;
    }

    // ==========================================
    // MÉTODOS DE INVENTARIO
    // ==========================================

    /**
     * Devuelve true si el producto está activo
     * y su cantidad es menor o igual
     * al stock mínimo configurado.
     */
    public boolean tieneStockBajo() {

        if (!activo || cantidad == null) {
            return false;
        }

        return cantidad.compareTo(stockMinimo) <= 0;
    }

    /**
     * Devuelve true si el producto está activo
     * y no tiene existencias.
     */
    public boolean estaAgotado() {

        if (!activo || cantidad == null) {
            return false;
        }

        return cantidad.compareTo(BigDecimal.ZERO) == 0;
    }

    /**
     * Calcula la ganancia bruta
     * estimada por unidad.
     */
    public BigDecimal calcularGananciaUnidad() {

        if (precioCompra == null || precioVenta == null) {
            return BigDecimal.ZERO;
        }

        return precioVenta.subtract(precioCompra);
    }

    /**
     * Calcula el valor del inventario
     * utilizando el precio de compra.
     */
    public BigDecimal calcularValorInventario() {

        if (precioCompra == null || cantidad == null) {
            return BigDecimal.ZERO;
        }

        return precioCompra.multiply(cantidad);
    }
}
