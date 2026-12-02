package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.model.UnidadMedida;

import org.junit.jupiter.api.Test;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class DaoBaseTest {

    /*
     * DAO de prueba.
     * Trabaja en memoria y no necesita SQL Server.
     */
    static class DaoPrueba extends DaoBase<UnidadMedida> {

        private final List<UnidadMedida> datos =
                new LinkedList<>();

        DaoPrueba() {
            super("Unidad de Medida");

            datos.add(new UnidadMedida(
                    1, "Unidad", "und", true
            ));

            datos.add(new UnidadMedida(
                    2, "Kilogramo", "kg", true
            ));

            datos.add(new UnidadMedida(
                    3, "Litro", "L", false
            ));
        }

        @Override
        protected boolean estaActivo(UnidadMedida unidad) {
            return unidad.isActivo();
        }

        @Override
        public List<UnidadMedida> listar() {
            return new ArrayList<>(datos);
        }

        @Override
        public UnidadMedida obtenerPorId(int id) {
            for (UnidadMedida unidad : datos) {
                if (unidad.getIdUnidadMedida() == id) {
                    return unidad;
                }
            }
            return null;
        }

        @Override
        public UnidadMedida guardar(UnidadMedida unidad) {
            datos.removeIf(
                    u -> u.getIdUnidadMedida()
                            == unidad.getIdUnidadMedida()
            );

            datos.add(unidad);
            return unidad;
        }

        @Override
        public boolean desactivar(int id) {
            UnidadMedida unidad = obtenerPorId(id);

            if (unidad == null || !unidad.isActivo()) {
                return false;
            }

            unidad.setActivo(false);
            return true;
        }
    }

    // =====================================
    // PRUEBA 1: FILTRAR ACTIVOS
    // =====================================

    @Test
    void debeListarSoloUnidadesActivas()
            throws SQLException {

        DaoPrueba dao = new DaoPrueba();

        List<UnidadMedida> activas =
                dao.listarActivos();

        assertEquals(2, activas.size());

        assertTrue(activas.get(0).isActivo());
        assertTrue(activas.get(1).isActivo());
    }

    // =====================================
    // PRUEBA 2: SOBRECARGA
    // =====================================

    @Test
    void debeRespetarLimite()
            throws SQLException {

        DaoPrueba dao = new DaoPrueba();

        assertEquals(
                1,
                dao.listarActivos(1).size()
        );

        assertEquals(
                2,
                dao.listarActivos().size()
        );
    }

    // =====================================
    // PRUEBA 3: VALIDACIÓN
    // =====================================

    @Test
    void debeRechazarLimiteInvalido() {

        DaoPrueba dao = new DaoPrueba();

        assertThrows(
                IllegalArgumentException.class,
                () -> dao.listarActivos(0)
        );
    }

    // =====================================
    // PRUEBA 4: POLIMORFISMO
    // =====================================

    @Test
    void debeFuncionarMedianteInterfaz()
            throws SQLException {

        CrudDAO<UnidadMedida> dao =
                new DaoPrueba();

        assertEquals(3, dao.listar().size());

        assertEquals(
                "Kilogramo",
                dao.obtenerPorId(2).getNombreUnidad()
        );

        assertTrue(dao.desactivar(1));

        assertFalse(
                dao.obtenerPorId(1).isActivo()
        );
    }

    // =====================================
    // PRUEBA 5: COLECCIONES
    // =====================================

    @Test
    void debeManipularColecciones() {

        List<String> nombres =
                new LinkedList<>();

        nombres.add("Unidad");
        nombres.add("Kilogramo");
        nombres.add("Litro");

        assertEquals(
                "Kilogramo",
                nombres.get(1)
        );

        nombres.remove("Litro");

        assertEquals(2, nombres.size());
        assertFalse(nombres.contains("Litro"));

        int contador = 0;

        for (String nombre : nombres) {
            assertNotNull(nombre);
            contador++;
        }

        assertEquals(2, contador);
    }
    // PRUEBA 6: COLLECTION Y FOR TRADICIONAL
    @Test
    void debeContarInactivosConForTradicionalYCollection()
            throws SQLException {
        DaoPrueba dao = new DaoPrueba();
        assertEquals(1, dao.contarInactivos());
    }

}

