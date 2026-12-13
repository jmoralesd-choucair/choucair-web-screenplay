package co.com.choucair.saucedemo.utils;

import co.com.choucair.saucedemo.credentials.CredentialsSources;
import co.com.choucair.saucedemo.models.Credentials;

/**
 * Datos de prueba públicos de SauceDemo (https://www.saucedemo.com).
 */
public final class TestData {

    private TestData() {
    }

    /** Credenciales válidas del usuario indicado; la contraseña viene de la fuente activa. */
    public static Credentials validPasswordFor(String username) {
        return CredentialsSources.current().credentialsFor(username);
    }

    public static Credentials standardUser() {
        return validPasswordFor(Constants.STANDARD_USER);
    }
}
