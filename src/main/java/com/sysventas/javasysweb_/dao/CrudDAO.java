
package com.sysventas.javasysweb_.dao;

import java.sql.SQLException;
import java.util.List;

public interface CrudDAO<T> {

    List<T> listar() throws SQLException;

    T obtenerPorId(int id) throws SQLException;

    T guardar(T entidad) throws SQLException;

    boolean desactivar(int id) throws SQLException;
}

