package co.com.choucair.saucedemo.interactions;

import net.serenitybdd.annotations.Step;
import net.serenitybdd.core.pages.WebElementFacade;
import net.serenitybdd.screenplay.Actor;
import net.serenitybdd.screenplay.Interaction;
import net.serenitybdd.screenplay.targets.Target;

import static net.serenitybdd.screenplay.Tasks.instrumented;

/**
 * Escribe un dato sensible en un campo sin mostrarlo en el reporte de Serenity.
 */
public class EnterSecret implements Interaction {

    private final String secret;
    private final Target target;

    public EnterSecret(String secret, Target target) {
        this.secret = secret;
        this.target = target;
    }

    public static EnterSecretBuilder theValue(String secret) {
        return new EnterSecretBuilder(secret);
    }

    @Override
    @Step("{0} ingresa la contraseña ••••••")
    public <T extends Actor> void performAs(T actor) {
        WebElementFacade field = target.resolveFor(actor);
        field.clear();
        field.sendKeys(secret);
    }

    public static class EnterSecretBuilder {
        private final String secret;

        EnterSecretBuilder(String secret) {
            this.secret = secret;
        }

        public EnterSecret into(Target target) {
            return instrumented(EnterSecret.class, secret, target);
        }
    }
}
