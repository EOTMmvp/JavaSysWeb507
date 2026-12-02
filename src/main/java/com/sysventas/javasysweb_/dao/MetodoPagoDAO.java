
package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionDB;
import com.sysventas.javasysweb_.model.MetodoPago;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;


public class MetodoPagoDAO
        extends DaoBase<MetodoPago> {

    public MetodoPagoDAO() {
        super("Método de Pago");
    }

    @Override
    protected boolean estaActivo(MetodoPago metodo) {
        return metodo.isActivo();
    }


    // ======================================
    // LISTAR MÉTODOS DE PAGO
    // ======================================

    @Override
    public List<MetodoPago> listar()
            throws SQLException {

        List<MetodoPago> metodos =
                new ArrayList<>();

        String sql = "{call dbo.sp_MetodoPago_Listar}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql);

                ResultSet resultado =
                        sentencia.executeQuery()
        ) {

            while (resultado.next()) {
                metodos.add(
                        convertirMetodoPago(resultado)
                );
            }
        }

        return metodos;
    }

    // ======================================
    // OBTENER MÉTODO POR ID
    // ======================================

    @Override
    public MetodoPago obtenerPorId(int id)
            throws SQLException {

        if (id <= 0) {
            return null;
        }

        String sql =
                "{call dbo.sp_MetodoPago_Obtener(?)}";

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
                    return convertirMetodoPago(resultado);
                }
            }
        }

        return null;
    }

    // ======================================
    // REGISTRAR O ACTUALIZAR MÉTODO DE PAGO
    // ======================================

    @Override
    public MetodoPago guardar(MetodoPago metodo)
            throws SQLException {

        validarMetodoPago(metodo);

        String sql =
                "{call dbo.sp_MetodoPago_Guardar(?, ?, ?, ?)}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql)
        ) {

            sentencia.setInt(
                    1, metodo.getIdMetodoPago()
            );

            sentencia.setString(
                    2, metodo.getNombreMetodo().trim()
            );

            sentencia.setString(
                    3,
                    metodo.getDescripcion() == null
                            ? ""
                            : metodo.getDescripcion().trim()
            );

            sentencia.setBoolean(
                    4, metodo.isActivo()
            );

            try (
                    ResultSet resultado =
                            sentencia.executeQuery()
            ) {

                if (resultado.next()) {
                    return convertirMetodoPago(resultado);
                }
            }
        }

        return null;
    }

    // ======================================
    // DESACTIVAR MÉTODO DE PAGO
    // ======================================

    @Override
    public boolean desactivar(int id)
            throws SQLException {

        if (id <= 0) {
            throw new IllegalArgumentException(
                    "Identificador inválido."
            );
        }

        String sql =
                "{call dbo.sp_MetodoPago_Desactivar(?)}";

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

    private void validarMetodoPago(MetodoPago metodo) {

        if (metodo == null) {
            throw new IllegalArgumentException(
                    "El método de pago no puede ser nulo."
            );
        }

        if (metodo.getIdMetodoPago() < 0) {
            throw new IllegalArgumentException(
                    "Identificador inválido."
            );
        }

        String nombre = metodo.getNombreMetodo();

        if (nombre == null ||
                nombre.isBlank() ||
                nombre.trim().length() > 60) {

            throw new IllegalArgumentException(
                    "El nombre es obligatorio y admite " +
                            "hasta 60 caracteres."
            );
        }

        String descripcion = metodo.getDescripcion();

        if (descripcion != null &&
                descripcion.trim().length() > 200) {

            throw new IllegalArgumentException(
                    "La descripción admite hasta " +
                            "200 caracteres."
            );
        }
    }

    // ======================================
    // RESULTSET A OBJETO JAVA
    // ======================================

    private MetodoPago convertirMetodoPago(
            ResultSet resultado)
            throws SQLException {

        MetodoPago metodo = new MetodoPago();

        metodo.setIdMetodoPago(
                resultado.getInt("IdMetodoPago")
        );

        metodo.setNombreMetodo(
                resultado.getString("NombreMetodo")
        );

        metodo.setDescripcion(
                resultado.getString("Descripcion")
        );

        metodo.setActivo(
                resultado.getBoolean("Activo")
        );

        return metodo;
    }
}

