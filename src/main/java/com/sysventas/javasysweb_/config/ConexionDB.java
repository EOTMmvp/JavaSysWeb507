
package com.sysventas.javasysweb_.config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class ConexionDB {

    private ConexionDB() {
        // Evita crear instancias de esta clase.
    }

    public static Connection getConexion()
            throws SQLException {

        String url = System.getenv("DB_URL");
        String usuario = System.getenv("DB_USER");
        String clave = System.getenv("DB_PASSWORD");

        if (url == null || url.isBlank()) {
            throw new SQLException(
                    "Falta configurar DB_URL");
        }

        if (usuario == null || usuario.isBlank()) {
            throw new SQLException(
                    "Falta configurar DB_USER");
        }

        if (clave == null || clave.isBlank()) {
            throw new SQLException(
                    "Falta configurar DB_PASSWORD");
        }

        try {
            Class.forName(
                    "com.microsoft.sqlserver.jdbc.SQLServerDriver"
            );
        } catch (ClassNotFoundException e) {
            throw new SQLException(
                    "No se encontró el controlador JDBC", e
            );
        }

        return DriverManager.getConnection(
                url, usuario, clave
        );
    }
}
