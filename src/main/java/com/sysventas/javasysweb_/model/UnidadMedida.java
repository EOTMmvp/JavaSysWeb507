
package com.sysventas.javasysweb_.model;

public class UnidadMedida {

    // Atributos privados: encapsulamiento.
    private int idUnidadMedida;
    private String nombreUnidad;
    private String abreviatura;
    private boolean activo;

    // Constructor vacío.
    public UnidadMedida() {
    }

    // Constructor completo.
    public UnidadMedida(
            int idUnidadMedida,
            String nombreUnidad,
            String abreviatura,
            boolean activo) {

        this.idUnidadMedida = idUnidadMedida;
        this.nombreUnidad = nombreUnidad;
        this.abreviatura = abreviatura;
        this.activo = activo;
    }

    // Getters y setters.

    public int getIdUnidadMedida() {
        return idUnidadMedida;
    }

    public void setIdUnidadMedida(int idUnidadMedida) {
        this.idUnidadMedida = idUnidadMedida;
    }

    public String getNombreUnidad() {
        return nombreUnidad;
    }

    public void setNombreUnidad(String nombreUnidad) {
        this.nombreUnidad = nombreUnidad;
    }

    public String getAbreviatura() {
        return abreviatura;
    }

    public void setAbreviatura(String abreviatura) {
        this.abreviatura = abreviatura;
    }

    public boolean isActivo() {
        return activo;
    }

    public void setActivo(boolean activo) {
        this.activo = activo;
    }
}
