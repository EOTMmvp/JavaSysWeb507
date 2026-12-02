
package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionDB;
import com.sysventas.javasysweb_.model.Usuario;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;

public class AutenticacionDAO {

    public Usuario autenticar(String nombreUsuario, String clave)
            throws SQLException {

        if (nombreUsuario == null ||
                nombreUsuario.isBlank() ||
                clave == null || clave.isBlank()) {
            return null;
        }

        try (Connection cn = ConexionDB.getConexion();
             CallableStatement stmt = cn.prepareCall(
                     "{call dbo.sp_loginUsuario(?)}"
             )) {

            stmt.setString(1, nombreUsuario.trim());

            try (ResultSet rs = stmt.executeQuery()) {

                if (!rs.next()) {
                    return null;
                }

                String hashClave = rs.getString("HashClave");
                boolean activo = rs.getBoolean("Activo");

                if (!activo || hashClave == null) {
                    return null;
                }

                boolean claveCorrecta;

                try {
                    claveCorrecta = BCrypt.checkpw(
                            clave, hashClave
                    );
                } catch (IllegalArgumentException e) {
                    return null;
                }

                if (!claveCorrecta) {
                    return null;
                }

                return new Usuario(
                        rs.getInt("IdUsuario"),
                        rs.getInt("IdRol"),
                        rs.getString("NombreRol"),
                        rs.getString("NombreCompleto"),
                        rs.getString("NombreUsuario"),
                        rs.getBoolean("ResetearClave"),
                        activo
                );
            }
        }
    }
}
