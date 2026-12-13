package co.com.choucair.saucedemo.credentials;

import co.com.choucair.saucedemo.models.Credentials;
import net.serenitybdd.model.environment.EnvironmentSpecificConfiguration;
import net.thucydides.model.util.EnvironmentVariables;
import net.thucydides.model.environment.SystemEnvironmentVariables;

/**
 * Lee {@value #PROPERTY} de serenity.conf (respeta el bloque del ambiente activo).
 */
public class SerenityConfigCredentials implements CredentialsSource {

    public static final String PROPERTY = "credentials.password";

    @Override
    public Credentials credentialsFor(String username) {
        EnvironmentVariables variables = SystemEnvironmentVariables.currentEnvironmentVariables();
        String password = EnvironmentSpecificConfiguration.from(variables)
                .getOptionalProperty(PROPERTY)
                .orElseThrow(() -> new IllegalStateException(
                        "Falta '" + PROPERTY + "' en serenity.conf"));
        return new Credentials(username, password);
    }
}
