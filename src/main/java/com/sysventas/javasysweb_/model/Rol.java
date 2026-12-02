
package com.sysventas.javasysweb_.model;

/**
 * Representa un rol de acceso del sistema.
 *
 * Corresponde a la tabla dbo.Rol de SQL Server.
 */
public class Rol {

    // =====================================
    // ATRIBUTOS PRIVADOS
    // =====================================

    private int idRol;
    private String nombreRol;
    private boolean activo;

    // =====================================
    // CONSTRUCTOR VACÍO
    // =====================================

    public Rol() {
    }

    // =====================================
    // CONSTRUCTOR CON PARÁMETROS
    // =====================================

    public Rol(
            int idRol,
            String nombreRol,
            boolean activo) {

        this.idRol = idRol;
        this.nombreRol = nombreRol;
        this.activo = activo;
    }

    // =====================================
    // GETTERS Y SETTERS
    // =====================================

    public int getIdRol() {
        return idRol;
    }

    public void setIdRol(int idRol) {
        this.idRol = idRol;
    }

    public String getNombreRol() {
        return nombreRol;
    }

    public void setNombreRol(String nombreRol) {
        this.nombreRol = nombreRol;
    }

    public boolean isActivo() {
        return activo;
    }

    public void setActivo(boolean activo) {
        this.activo = activo;
    }

    // =====================================
    // SOBRESCRITURA DEL MÉTODO toString()
    // =====================================

    @Override
    public String toString() {
        return "Rol{" +
                "idRol=" + idRol +
                ", nombreRol='" + nombreRol + '\'' +
                ", activo=" + activo +
                '}';
    }
}
