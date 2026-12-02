
package com.sysventas.javasysweb_.dao;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

/**
 * Clase abstracta que reúne operaciones comunes
 * de los DAO del sistema JavaSysWeb.
 *
 * @param <T> Tipo de entidad administrada.
 */
public abstract class DaoBase<T>
        implements CrudDAO<T> {

    // Atributo privado y final.
    private final String nombreEntidad;

    // Constructor utilizado por las clases hijas.
    protected DaoBase(String nombreEntidad) {

        if (nombreEntidad == null ||
                nombreEntidad.isBlank()) {

            throw new IllegalArgumentException(
                    "El nombre de la entidad es obligatorio."
            );
        }

        this.nombreEntidad = nombreEntidad;
    }

    public final String getNombreEntidad() {
        return nombreEntidad;
    }

    // =====================================
    // MÉTODO ABSTRACTO
    // Cada DAO define cómo comprobar
    // si su entidad está activa.
    // =====================================
    protected abstract boolean estaActivo(T entidad);

    // =====================================
    // MÉTODO HEREDADO: LISTAR ACTIVOS
    // =====================================
    public final List<T> listarActivos()
            throws SQLException {

        return listarActivos(Integer.MAX_VALUE);
    }

    // =====================================
    // SOBRECARGA: LISTAR ACTIVOS CON LÍMITE
    // =====================================
    public final List<T> listarActivos(int limite)
            throws SQLException {

        if (limite <= 0) {
            throw new IllegalArgumentException(
                    "El límite debe ser mayor que cero."
            );
        }

        List<T> activos = new ArrayList<>();

        // Ejecuta el listar() de la clase hija.
        for (T entidad : listar()) {

            if (entidad != null && estaActivo(entidad)) {

                activos.add(entidad);

                if (activos.size() >= limite) {
                    break;
                }
            }
        }

        return activos;
    }

    // =====================================
    // VALIDACIÓN COMPARTIDA
    // =====================================
    protected final void validarIdPositivo(int id) {

        if (id <= 0) {
            throw new IllegalArgumentException(
                    "El identificador de " +
                            nombreEntidad +
                            " debe ser positivo."
            );
        }
    }
    /**
     * Cuenta las entidades inactivas utilizando Collection y
     * un bucle for tradicional con indice.
     * Es una operacion de consulta: no cambia la base de datos.
     */
    public final int contarInactivos() throws SQLException {
        List<T> registros = listar();
        Collection<T> inactivos = new ArrayList<>();

        for (int i = 0; i < registros.size(); i++) {
            T entidad = registros.get(i);
            if (entidad != null && !estaActivo(entidad)) {
                inactivos.add(entidad);
            }
        }

        return inactivos.size();
    }

}