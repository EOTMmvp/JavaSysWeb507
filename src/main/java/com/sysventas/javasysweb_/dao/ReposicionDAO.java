
package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionDB;
import com.sysventas.javasysweb_.model.ReposicionProducto;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.util.ArrayList;
import java.util.List;

/**
 * JAVASYSWEB 507
 *
 * DAO para el módulo de Reposición Inteligente.
 *
 * Consulta los productos que necesitan reposición
 * mediante el procedimiento almacenado:
 *
 * dbo.sp_Producto_Reposicion
 *
 * No modifica existencias ni genera movimientos.
 */
public class ReposicionDAO {

    private static final String SP_REPOSICION =
            "{call dbo.sp_Producto_Reposicion}";

    /**
     * Obtiene todos los productos activos cuya cantidad
     * disponible es inferior a su stock mínimo.
     *
     * @return Lista de productos que necesitan reposición.
     * @throws SQLException Si ocurre un error en SQL Server.
     */
    public List<ReposicionProducto> listar()
            throws SQLException {

        List<ReposicionProducto> productos =
                new ArrayList<>();

        try (
                Connection conexion =
                        ConexionDB.getConexion();

                CallableStatement sentencia =
                        conexion.prepareCall(SP_REPOSICION);

                ResultSet resultado =
                        sentencia.executeQuery()
        ) {

            while (resultado.next()) {

                ReposicionProducto producto =
                        new ReposicionProducto();

                producto.setIdProducto(
                        resultado.getInt("IdProducto")
                );

                producto.setCodigo(
                        resultado.getString("Codigo")
                );

                producto.setDescripcion(
                        resultado.getString("Descripcion")
                );

                producto.setNombreCategoria(
                        resultado.getString("NombreCategoria")
                );

                producto.setCantidad(
                        resultado.getBigDecimal("Cantidad")
                );

                producto.setStockMinimo(
                        resultado.getBigDecimal("StockMinimo")
                );

                producto.setPrecioCompra(
                        resultado.getBigDecimal("PrecioCompra")
                );

                producto.setCantidadReponer(
                        resultado.getBigDecimal("CantidadReponer")
                );

                producto.setCostoReposicion(
                        resultado.getBigDecimal("CostoReposicion")
                );

                producto.setEstadoReposicion(
                        resultado.getString("EstadoReposicion")
                );

                productos.add(producto);
            }
        }

        return productos;
    }
}
