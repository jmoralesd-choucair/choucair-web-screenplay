package co.com.choucair.saucedemo.credentials;

/**
 * Elige la fuente de credenciales: entorno si está definida la contraseña,
 * de lo contrario serenity.conf.
 */
public final class CredentialsSources {

    private CredentialsSources() {
    }

    public static CredentialsSource current() {
        return EnvironmentCredentials.isDefined()
                ? new EnvironmentCredentials()
                : new SerenityConfigCredentials();
    }
}
