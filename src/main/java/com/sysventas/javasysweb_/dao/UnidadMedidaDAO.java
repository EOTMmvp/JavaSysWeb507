
package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionDB;
import com.sysventas.javasysweb_.model.UnidadMedida;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;


public class UnidadMedidaDAO
        extends DaoBase<UnidadMedida> {

    public UnidadMedidaDAO() {
        super("Unidad de Medida");
    }

    @Override
    protected boolean estaActivo(UnidadMedida unidad) {
        return unidad.isActivo();
    }


    // ======================================
    // LISTAR UNIDADES DE MEDIDA
    // ======================================

    @Override
    public List<UnidadMedida> listar()
            throws SQLException {

        List<UnidadMedida> unidades =
                new ArrayList<>();

        String sql = "{call dbo.sp_UnidadMedida_Listar}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql);

                ResultSet resultado =
                        sentencia.executeQuery()
        ) {

            while (resultado.next()) {
                unidades.add(
                        convertirUnidad(resultado)
                );
            }
        }

        return unidades;
    }

    // ======================================
    // OBTENER UNIDAD POR ID
    // ======================================

    @Override
    public UnidadMedida obtenerPorId(int id)
            throws SQLException {

        if (id <= 0) {
            return null;
        }

        String sql =
                "{call dbo.sp_UnidadMedida_Obtener(?)}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql)
        ) {

            sentencia.setInt(1, id);

            try (
                    ResultSet resultado =
                            sentencia.executeQuery()
            ) {

                if (resultado.next()) {
                    return convertirUnidad(resultado);
                }
            }
        }

        return null;
    }

    // ======================================
    // REGISTRAR O ACTUALIZAR UNIDAD
    // ======================================

    @Override
    public UnidadMedida guardar(UnidadMedida unidad)
            throws SQLException {

        validarUnidad(unidad);

        String sql =
                "{call dbo.sp_UnidadMedida_Guardar(?, ?, ?, ?)}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql)
        ) {

            sentencia.setInt(
                    1, unidad.getIdUnidadMedida()
            );

            sentencia.setString(
                    2, unidad.getNombreUnidad().trim()
            );

            sentencia.setString(
                    3, unidad.getAbreviatura().trim()
            );

            sentencia.setBoolean(
                    4, unidad.isActivo()
            );

            try (
                    ResultSet resultado =
                            sentencia.executeQuery()
            ) {

                if (resultado.next()) {
                    return convertirUnidad(resultado);
                }
            }
        }

        return null;
    }

    // ======================================
    // DESACTIVAR UNIDAD
    // ======================================

    @Override
    public boolean desactivar(int id)
            throws SQLException {

        if (id <= 0) {
            throw new IllegalArgumentException(
                    "El identificador debe ser positivo."
            );
        }

        String sql =
                "{call dbo.sp_UnidadMedida_Desactivar(?)}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql)
        ) {

            sentencia.setInt(1, id);

            try (
                    ResultSet resultado =
                            sentencia.executeQuery()
            ) {

                return resultado.next()
                        && resultado.getInt(
                        "FilasActualizadas"
                ) == 1;
            }
        }
    }

    // ======================================
    // VALIDACIONES
    // ======================================

    private void validarUnidad(UnidadMedida unidad) {

        if (unidad == null) {
            throw new IllegalArgumentException(
                    "La unidad no puede ser nula."
            );
        }

        if (unidad.getIdUnidadMedida() < 0) {
            throw new IllegalArgumentException(
                    "Identificador inválido."
            );
        }

        String nombre = unidad.getNombreUnidad();

        if (nombre == null ||
                nombre.isBlank() ||
                nombre.trim().length() > 60) {

            throw new IllegalArgumentException(
                    "El nombre es obligatorio y admite " +
                            "hasta 60 caracteres."
            );
        }

        String abreviatura = unidad.getAbreviatura();

        if (abreviatura == null ||
                abreviatura.isBlank() ||
                abreviatura.trim().length() > 15) {

            throw new IllegalArgumentException(
                    "La abreviatura es obligatoria y " +
                            "admite hasta 15 caracteres."
            );
        }
    }

    // ======================================
    // RESULTSET A OBJETO JAVA
    // ======================================

    private UnidadMedida convertirUnidad(
            ResultSet resultado)
            throws SQLException {

        UnidadMedida unidad = new UnidadMedida();

        unidad.setIdUnidadMedida(
                resultado.getInt("IdUnidadMedida")
        );

        unidad.setNombreUnidad(
                resultado.getString("NombreUnidad")
        );

        unidad.setAbreviatura(
                resultado.getString("Abreviatura")
        );

        unidad.setActivo(
                resultado.getBoolean("Activo")
        );

        return unidad;
    }
}
