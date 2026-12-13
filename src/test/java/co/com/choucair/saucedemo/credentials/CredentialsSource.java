package co.com.choucair.saucedemo.credentials;

import co.com.choucair.saucedemo.models.Credentials;

/**
 * Origen de las credenciales de prueba. Para agregar una fuente nueva (por ejemplo un
 * gestor de secretos) basta con implementar esta interfaz: las tareas no cambian.
 */
public interface CredentialsSource {

    Credentials credentialsFor(String username);
}
