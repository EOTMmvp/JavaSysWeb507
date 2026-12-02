
package com.sysventas.javasysweb_.model;

public class MetodoPago {

    // =====================================
    // ATRIBUTOS PRIVADOS
    // =====================================

    private int idMetodoPago;
    private String nombreMetodo;
    private String descripcion;
    private boolean activo;

    // =====================================
    // CONSTRUCTOR VACÍO
    // =====================================

    public MetodoPago() {
    }

    // =====================================
    // CONSTRUCTOR COMPLETO
    // =====================================

    public MetodoPago(
            int idMetodoPago,
            String nombreMetodo,
            String descripcion,
            boolean activo) {

        this.idMetodoPago = idMetodoPago;
        this.nombreMetodo = nombreMetodo;
        this.descripcion = descripcion;
        this.activo = activo;
    }

    // =====================================
    // GETTERS Y SETTERS
    // =====================================

    public int getIdMetodoPago() {
        return idMetodoPago;
    }

    public void setIdMetodoPago(int idMetodoPago) {
        this.idMetodoPago = idMetodoPago;
    }

    public String getNombreMetodo() {
        return nombreMetodo;
    }

    public void setNombreMetodo(String nombreMetodo) {
        this.nombreMetodo = nombreMetodo;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public void setDescripcion(String descripcion) {
        this.descripcion = descripcion;
    }

    public boolean isActivo() {
        return activo;
    }

    public void setActivo(boolean activo) {
        this.activo = activo;
    }
}
