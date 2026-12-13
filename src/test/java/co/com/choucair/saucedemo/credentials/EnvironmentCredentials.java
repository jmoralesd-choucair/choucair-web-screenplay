package co.com.choucair.saucedemo.credentials;

import co.com.choucair.saucedemo.models.Credentials;

/**
 * Lee la contraseña de la variable de entorno {@value #ENV_VARIABLE}
 * o de la propiedad de sistema {@value #SYSTEM_PROPERTY}.
 */
public class EnvironmentCredentials implements CredentialsSource {

    public static final String ENV_VARIABLE = "SAUCE_PASSWORD";
    public static final String SYSTEM_PROPERTY = "sauce.password";

    /** Indica si la contraseña está definida en el entorno o en la propiedad de sistema. */
    public static boolean isDefined() {
        return password() != null;
    }

    @Override
    public Credentials credentialsFor(String username) {
        String password = password();
        if (password == null) {
            throw new IllegalStateException("Defina la variable de entorno " + ENV_VARIABLE
                    + " o la propiedad -D" + SYSTEM_PROPERTY);
        }
        return new Credentials(username, password);
    }

    private static String password() {
        String value = System.getenv(ENV_VARIABLE);
        if (value == null || value.isBlank()) {
            value = System.getProperty(SYSTEM_PROPERTY);
        }
        return value == null || value.isBlank() ? null : value;
    }
}
