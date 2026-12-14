package co.com.choucair.saucedemo.stepdefinitions;

import co.com.choucair.saucedemo.questions.CurrentUrl;
import co.com.choucair.saucedemo.questions.InjectedElements;
import co.com.choucair.saucedemo.questions.JavaScriptAlert;
import co.com.choucair.saucedemo.questions.PasswordFieldType;
import co.com.choucair.saucedemo.tasks.Login;
import co.com.choucair.saucedemo.tasks.OpenProtectedPage;
import co.com.choucair.saucedemo.tasks.TypePassword;
import co.com.choucair.saucedemo.userinterfaces.LoginPage;
import co.com.choucair.saucedemo.utils.Constants;
import co.com.choucair.saucedemo.utils.Payloads;
import io.cucumber.java.ParameterType;
import io.cucumber.java.es.Cuando;
import io.cucumber.java.es.Entonces;
import net.serenitybdd.screenplay.Actor;
import net.serenitybdd.screenplay.ensure.Ensure;

import static net.serenitybdd.screenplay.GivenWhenThen.seeThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.equalTo;
import static org.hamcrest.Matchers.not;

public class SecurityStepDefinitions {

    /** Texto libre sin comillas obligatorias, para poder escribir payloads que contienen " y '. */
    @ParameterType(name = "carga", value = ".+")
    public String carga(String text) {
        return text;
    }

    @Cuando("{actor} intenta ingresar con el usuario {carga} y la contraseña {carga}")
    public void intentaIngresarConCarga(Actor actor, String usuario, String contrasena) {
        actor.attemptsTo(Login.with(Payloads.resolve(usuario), Payloads.resolve(contrasena)));
    }

    @Cuando("{actor} escribe la contraseña {carga} sin enviar el formulario")
    public void escribeLaContrasenaSinEnviar(Actor actor, String contrasena) {
        actor.attemptsTo(TypePassword.withoutSubmitting(Payloads.resolve(contrasena)));
    }

    @Cuando("{actor} abre directamente la página de productos sin iniciar sesión")
    public void abreDirectamenteLaPaginaDeProductos(Actor actor) {
        actor.attemptsTo(OpenProtectedPage.inventoryWithoutLogin());
    }

    @Entonces("{actor} sigue en la página de inicio de sesión")
    public void sigueEnLaPaginaDeInicioDeSesion(Actor actor) {
        actor.should(seeThat(CurrentUrl.ofTheBrowser(), not(containsString(Constants.INVENTORY_PATH))));
        actor.attemptsTo(Ensure.that(LoginPage.LOGIN_BUTTON).isDisplayed());
    }

    @Entonces("{actor} comprueba que no se abrió ningún alert de JavaScript")
    public void noSeAbrioNingunAlert(Actor actor) {
        actor.should(seeThat(JavaScriptAlert.isPresent(), equalTo(false)));
    }

    @Entonces("{actor} comprueba que no se inyectaron elementos en la página")
    public void noSeInyectaronElementos(Actor actor) {
        actor.should(seeThat(InjectedElements.count(), equalTo(0L)));
    }

    @Entonces("{actor} comprueba que el campo de contraseña oculta lo que se escribe")
    public void elCampoDeContrasenaOcultaLoEscrito(Actor actor) {
        actor.should(seeThat(PasswordFieldType.value(), equalTo("password")));
    }
}
