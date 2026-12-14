package co.com.choucair.saucedemo.questions;

import co.com.choucair.saucedemo.userinterfaces.LoginPage;
import net.serenitybdd.screenplay.Question;
import net.serenitybdd.screenplay.questions.Attribute;

/**
 * Valor del atributo type del campo contraseña ("password" oculta lo que se escribe).
 */
public class PasswordFieldType {

    private PasswordFieldType() {
    }

    public static Question<String> value() {
        return Question.about("el tipo del campo contraseña").answeredBy(
                actor -> Attribute.of(LoginPage.PASSWORD).named("type").answeredBy(actor));
    }
}
