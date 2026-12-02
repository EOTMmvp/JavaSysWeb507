
package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionDB;
import com.sysventas.javasysweb_.model.Producto;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * JAVASYSWEB 507
 *
 * Gestión de productos mediante
 * procedimientos almacenados de SQL Server.
 *
 * Operaciones:
 * - Listar
 * - Obtener por ID
 * - Guardar
 * - Desactivar
 * - Reactivar
 *
 * Incluye stock mínimo personalizado.
 */
public class ProductoDAO implements CrudDAO<Producto> {

    // ==========================================
    // 1. LISTAR PRODUCTOS
    // ==========================================

    @Override
    public List<Producto> listar()
            throws SQLException {

        List<Producto> productos = new ArrayList<>();

        String sql = "{call dbo.sp_Producto_Listar}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql);

                ResultSet resultado =
                        sentencia.executeQuery()
        ) {

            while (resultado.next()) {
                productos.add(
                        convertirProducto(resultado)
                );
            }
        }

        return productos;
    }

    // ==========================================
    // 2. OBTENER PRODUCTO POR ID
    // ==========================================

    @Override
    public Producto obtenerPorId(int idProducto)
            throws SQLException {

        if (idProducto <= 0) {
            return null;
        }

        String sql =
                "{call dbo.sp_Producto_Obtener(?)}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql)
        ) {

            sentencia.setInt(1, idProducto);

            try (
                    ResultSet resultado =
                            sentencia.executeQuery()
            ) {

                if (resultado.next()) {
                    return convertirProducto(resultado);
                }
            }
        }

        return null;
    }

    // ==========================================
    // 3. REGISTRAR O ACTUALIZAR PRODUCTO
    // ==========================================

    @Override
    public Producto guardar(Producto producto)
            throws SQLException {

        if (producto == null) {
            throw new IllegalArgumentException(
                    "El producto no puede ser nulo."
            );
        }

        BigDecimal stockMinimo =
                producto.getStockMinimo();

        if (stockMinimo == null
                || stockMinimo.compareTo(
                BigDecimal.ZERO) < 0
                || stockMinimo.compareTo(
                new BigDecimal("999999999.999")) > 0
                || stockMinimo.scale() > 3) {

            throw new IllegalArgumentException(
                    "El stock mínimo debe ser válido, "
                            + "no negativo y tener máximo 3 decimales."
            );
        }

        String sql =
                "{call dbo.sp_Producto_Guardar("
                        + "?, ?, ?, ?, ?, ?, ?, ?, ?"
                        + ")}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql)
        ) {

            // 1. ID del producto
            sentencia.setInt(
                    1,
                    producto.getIdProducto()
            );

            // 2. Categoría
            sentencia.setInt(
                    2,
                    producto.getIdCategoria()
            );

            // 3. Código
            sentencia.setString(
                    3,
                    producto.getCodigo()
            );

            // 4. Descripción
            sentencia.setString(
                    4,
                    producto.getDescripcion()
            );

            // 5. Precio de compra
            sentencia.setBigDecimal(
                    5,
                    producto.getPrecioCompra()
            );

            // 6. Precio de venta
            sentencia.setBigDecimal(
                    6,
                    producto.getPrecioVenta()
            );

            // 7. Cantidad
            sentencia.setBigDecimal(
                    7,
                    producto.getCantidad()
            );

            // 8. Estado
            sentencia.setBoolean(
                    8,
                    producto.isActivo()
            );

            // 9. Stock mínimo personalizado
            sentencia.setBigDecimal(
                    9,
                    stockMinimo
            );

            try (
                    ResultSet resultado =
                            sentencia.executeQuery()
            ) {

                if (resultado.next()) {
                    return convertirProducto(resultado);
                }
            }
        }

        return null;
    }

    // ==========================================
    // 4. DESACTIVAR PRODUCTO
    // ==========================================

    @Override
    public boolean desactivar(int idProducto)
            throws SQLException {

        if (idProducto <= 0) {
            return false;
        }

        Producto producto =
                obtenerPorId(idProducto);

        if (producto == null || !producto.isActivo()) {
            return false;
        }

        String sql =
                "{call dbo.sp_Producto_Desactivar(?)}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql)
        ) {

            sentencia.setInt(1, idProducto);
            sentencia.execute();
        }

        Producto actualizado =
                obtenerPorId(idProducto);

        return actualizado != null
                && !actualizado.isActivo();
    }

    // ==========================================
    // 5. REACTIVAR PRODUCTO
    // NUEVA FUNCIONALIDAD
    // ==========================================

    public boolean reactivar(int idProducto)
            throws SQLException {

        if (idProducto <= 0) {
            return false;
        }

        String sql =
                "{call dbo.sp_Producto_Reactivar(?)}";

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(sql)
        ) {

            sentencia.setInt(1, idProducto);

            // El procedimiento devuelve
            // FilasActualizadas = 1 si tuvo éxito.

            try (
                    ResultSet resultado =
                            sentencia.executeQuery()
            ) {

                if (resultado.next()) {

                    int filasActualizadas =
                            resultado.getInt(
                                    "FilasActualizadas"
                            );

                    return filasActualizadas == 1;
                }
            }
        }

        return false;
    }

    // ==========================================
    // 6. CONVERTIR RESULTADO SQL A PRODUCTO
    // ==========================================

    private Producto convertirProducto(
            ResultSet resultado)
            throws SQLException {

        Producto producto = new Producto(

                resultado.getInt("IdProducto"),

                resultado.getInt("IdCategoria"),

                resultado.getString("NombreCategoria"),

                resultado.getString("Codigo"),

                resultado.getString("Descripcion"),

                resultado.getBigDecimal("PrecioCompra"),

                resultado.getBigDecimal("PrecioVenta"),

                resultado.getBigDecimal("Cantidad"),

                resultado.getBoolean("Activo")
        );

        producto.setStockMinimo(
                resultado.getBigDecimal("StockMinimo")
        );

        return producto;
    }
}

