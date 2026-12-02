package com.sysventas.javasysweb_.config;

import org.mindrot.jbcrypt.BCrypt;
import java.util.Scanner;

public class GenerarHash {

    public static void main(String[] args) {

        Scanner scanner = new Scanner(System.in);

        System.out.print("Clave temporal de admin: ");
        String claveAdmin = scanner.nextLine();

        System.out.print("Clave temporal de empleado: ");
        String claveEmpleado = scanner.nextLine();

        if (claveAdmin.isBlank() || claveEmpleado.isBlank()) {
            System.out.println("Las claves no pueden estar vacias.");
            return;
        }

        String hashAdmin = BCrypt.hashpw(
                claveAdmin, BCrypt.gensalt(12)
        );

        String hashEmpleado = BCrypt.hashpw(
                claveEmpleado, BCrypt.gensalt(12)
        );

        System.out.println("\nHASH ADMINISTRADOR:");
        System.out.println(hashAdmin);

        System.out.println("\nHASH EMPLEADO:");
        System.out.println(hashEmpleado);
    }
}
