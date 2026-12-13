package co.com.choucair.saucedemo.tasks;

import co.com.choucair.saucedemo.interactions.EnterSecret;
import co.com.choucair.saucedemo.models.Credentials;
import co.com.choucair.saucedemo.userinterfaces.LoginPage;
import net.serenitybdd.screenplay.Performable;
import net.serenitybdd.screenplay.Task;
import net.serenitybdd.screenplay.actions.Click;
import net.serenitybdd.screenplay.actions.Enter;

public class Login {

    private Login() {
    }

    public static Performable with(Credentials credentials) {
        return Task.where("{0} inicia sesión con el " + credentials,
                Enter.theValue(credentials.username()).into(LoginPage.USERNAME),
                EnterSecret.theValue(credentials.password()).into(LoginPage.PASSWORD),
                Click.on(LoginPage.LOGIN_BUTTON));
    }

    public static Performable with(String username, String password) {
        return with(new Credentials(username, password));
    }
}
