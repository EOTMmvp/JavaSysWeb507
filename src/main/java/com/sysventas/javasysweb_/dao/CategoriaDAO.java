
package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionDB;
import com.sysventas.javasysweb_.model.Categoria;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;


public class CategoriaDAO
        extends DaoBase<Categoria> {

    public CategoriaDAO() {
        super("Categoría");
    }

    @Override
    protected boolean estaActivo(Categoria categoria) {
        return categoria.isActivo();
    }


    // ======================================
    // LISTAR CATEGORÍAS
    // ======================================

    @Override
    public List<Categoria> listar()
            throws SQLException {

        List<Categoria> categorias =
                new ArrayList<>();

        String sql = "{call dbo.sp_Categoria_Listar}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql);

                ResultSet resultado =
                        sentencia.executeQuery()
        ) {

            while (resultado.next()) {
                categorias.add(
                        convertirCategoria(resultado)
                );
            }
        }

        return categorias;
    }

    // ======================================
    // OBTENER CATEGORÍA POR ID
    // ======================================

    @Override
    public Categoria obtenerPorId(int id)
            throws SQLException {

        if (id <= 0) {
            return null;
        }

        String sql =
                "{call dbo.sp_Categoria_Obtener(?)}";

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
                    return convertirCategoria(resultado);
                }
            }
        }

        return null;
    }

    // ======================================
    // REGISTRAR O ACTUALIZAR CATEGORÍA
    // ======================================

    @Override
    public Categoria guardar(Categoria categoria)
            throws SQLException {

        validarCategoria(categoria);

        String sql =
                "{call dbo.sp_Categoria_Guardar(?, ?, ?, ?, ?)}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql)
        ) {

            sentencia.setInt(
                    1, categoria.getIdCategoria()
            );

            sentencia.setInt(
                    2, categoria.getIdUnidadMedida()
            );

            sentencia.setString(
                    3,
                    categoria.getNombreCategoria().trim()
            );

            sentencia.setString(
                    4,
                    categoria.getDescripcion() == null
                            ? ""
                            : categoria.getDescripcion().trim()
            );

            sentencia.setBoolean(
                    5, categoria.isActivo()
            );

            try (
                    ResultSet resultado =
                            sentencia.executeQuery()
            ) {

                if (resultado.next()) {
                    return convertirCategoria(resultado);
                }
            }
        }

        return null;
    }

    // ======================================
    // DESACTIVAR CATEGORÍA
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
                "{call dbo.sp_Categoria_Desactivar(?)}";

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
    // VALIDAR DATOS
    // ======================================

    private void validarCategoria(Categoria categoria) {

        if (categoria == null) {
            throw new IllegalArgumentException(
                    "La categoría no puede ser nula."
            );
        }

        if (categoria.getIdCategoria() < 0) {
            throw new IllegalArgumentException(
                    "Identificador de categoría inválido."
            );
        }

        if (categoria.getIdUnidadMedida() <= 0) {
            throw new IllegalArgumentException(
                    "Debes seleccionar una unidad de medida."
            );
        }

        String nombre = categoria.getNombreCategoria();

        if (nombre == null ||
                nombre.isBlank() ||
                nombre.trim().length() > 100) {

            throw new IllegalArgumentException(
                    "El nombre es obligatorio y admite " +
                            "hasta 100 caracteres."
            );
        }

        String descripcion = categoria.getDescripcion();

        if (descripcion != null &&
                descripcion.trim().length() > 250) {

            throw new IllegalArgumentException(
                    "La descripción admite hasta " +
                            "250 caracteres."
            );
        }
    }

    // ======================================
    // RESULTSET A OBJETO JAVA
    // ======================================

    private Categoria convertirCategoria(
            ResultSet resultado)
            throws SQLException {

        Categoria categoria = new Categoria();

        categoria.setIdCategoria(
                resultado.getInt("IdCategoria")
        );

        categoria.setIdUnidadMedida(
                resultado.getInt("IdUnidadMedida")
        );

        categoria.setNombreUnidad(
                resultado.getString("NombreUnidad")
        );

        categoria.setNombreCategoria(
                resultado.getString("NombreCategoria")
        );

        categoria.setDescripcion(
                resultado.getString("Descripcion")
        );

        categoria.setActivo(
                resultado.getBoolean("Activo")
        );

        return categoria;
    }
}

