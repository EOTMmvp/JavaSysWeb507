
package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionDB;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;

public class CambiarClaveDAO {

    public boolean cambiarClave(
            int idUsuario,
            String nuevaClave) throws SQLException {

        if (idUsuario <= 0 ||
                nuevaClave == null ||
                nuevaClave.isBlank()) {
            return false;
        }

        // Generar un nuevo hash BCrypt.
        String nuevoHash = BCrypt.hashpw(
                nuevaClave,
                BCrypt.gensalt(12)
        );

        // Ejecutar el procedimiento almacenado.
        String procedimiento =
                "{call dbo.sp_cambiarClave(?, ?)}";

        try (Connection conexion =
                     ConexionDB.getConexion();

             CallableStatement sentencia =
                     conexion.prepareCall(procedimiento)) {

            sentencia.setInt(1, idUsuario);
            sentencia.setString(2, nuevoHash);

            try (ResultSet resultado =
                         sentencia.executeQuery()) {

                return resultado.next()
                        && resultado.getInt(
                        "FilasActualizadas"
                ) == 1;
            }
        }
    }
}
