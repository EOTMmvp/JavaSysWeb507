
package com.sysventas.javasysweb_.model;

import java.math.BigDecimal;

/**
 * JAVASYSWEB 507
 * Modelo para las recomendaciones de reposición.
 *
 * Los datos se obtienen del procedimiento
 * dbo.sp_Producto_Reposicion.
 */
public class ReposicionProducto {

    private int idProducto;
    private String codigo;
    private String descripcion;
    private String nombreCategoria;

    private BigDecimal cantidad;
    private BigDecimal stockMinimo;
    private BigDecimal precioCompra;
    private BigDecimal cantidadReponer;
    private BigDecimal costoReposicion;

    private String estadoReposicion;

    public ReposicionProducto() {
    }

    public ReposicionProducto(
            int idProducto,
            String codigo,
            String descripcion,
            String nombreCategoria,
            BigDecimal cantidad,
            BigDecimal stockMinimo,
            BigDecimal precioCompra,
            BigDecimal cantidadReponer,
            BigDecimal costoReposicion,
            String estadoReposicion
    ) {
        this.idProducto = idProducto;
        this.codigo = codigo;
        this.descripcion = descripcion;
        this.nombreCategoria = nombreCategoria;
        this.cantidad = cantidad;
        this.stockMinimo = stockMinimo;
        this.precioCompra = precioCompra;
        this.cantidadReponer = cantidadReponer;
        this.costoReposicion = costoReposicion;
        this.estadoReposicion = estadoReposicion;
    }

    public int getIdProducto() {
        return idProducto;
    }

    public void setIdProducto(int idProducto) {
        this.idProducto = idProducto;
    }

    public String getCodigo() {
        return codigo;
    }

    public void setCodigo(String codigo) {
        this.codigo = codigo;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        this.descripcion = descripcion;
    }

    public String getNombreCategoria() {
        return nombreCategoria;
    }

    public void setNombreCategoria(String nombreCategoria) {
        this.nombreCategoria = nombreCategoria;
    }

    public BigDecimal getCantidad() {
        return cantidad;
    }

    public void setCantidad(BigDecimal cantidad) {
        this.cantidad = cantidad;
    }

    public BigDecimal getStockMinimo() {
        return stockMinimo;
    }

    public void setStockMinimo(BigDecimal stockMinimo) {
        this.stockMinimo = stockMinimo;
    }

    public BigDecimal getPrecioCompra() {
        return precioCompra;
    }

    public void setPrecioCompra(BigDecimal precioCompra) {
        this.precioCompra = precioCompra;
    }

    public BigDecimal getCantidadReponer() {
        return cantidadReponer;
    }

    public void setCantidadReponer(BigDecimal cantidadReponer) {
        this.cantidadReponer = cantidadReponer;
    }

    public BigDecimal getCostoReposicion() {
        return costoReposicion;
    }

    public void setCostoReposicion(BigDecimal costoReposicion) {
        this.costoReposicion = costoReposicion;
    }

    public String getEstadoReposicion() {
        return estadoReposicion;
    }

    public void setEstadoReposicion(String estadoReposicion) {
        this.estadoReposicion = estadoReposicion;
    }

    public boolean isAgotado() {
        return "AGOTADO".equalsIgnoreCase(estadoReposicion);
    }
}
