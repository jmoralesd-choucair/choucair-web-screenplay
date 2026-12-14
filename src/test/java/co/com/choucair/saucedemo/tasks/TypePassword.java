package co.com.choucair.saucedemo.tasks;

import co.com.choucair.saucedemo.interactions.EnterSecret;
import co.com.choucair.saucedemo.userinterfaces.LoginPage;
import net.serenitybdd.screenplay.Performable;
import net.serenitybdd.screenplay.Task;

public class TypePassword {

    private TypePassword() {
    }

    /** Escribe una contraseña en el formulario de login sin enviarlo. */
    public static Performable withoutSubmitting(String password) {
        return Task.where("{0} escribe una contraseña sin enviar el formulario",
                EnterSecret.theValue(password).into(LoginPage.PASSWORD));
    }
}
