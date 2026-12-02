
package com.sysventas.javasysweb_.config;

import java.sql.Connection;

public class ProbarConexion {

    public static void main(String[] args) {

        System.out.println(
                "Probando conexión con SQL Server..."
        );

        try (Connection cn = ConexionDB.getConexion()) {

            System.out.println(
                    "CONEXIÓN EXITOSA CON SQL SERVER"
            );

            System.out.println(
                    "Base de datos: " + cn.getCatalog()
            );

            System.out.println(
                    "Servidor: " +
                            cn.getMetaData().getDatabaseProductName()
            );

        } catch (Exception e) {

            System.err.println(
                    "ERROR DE CONEXIÓN: " + e.getMessage()
            );

            e.printStackTrace();
        }
    }
}
