package co.com.choucair.saucedemo.questions;

import net.serenitybdd.screenplay.Question;
import net.serenitybdd.screenplay.abilities.BrowseTheWeb;
import org.openqa.selenium.NoAlertPresentException;
import org.openqa.selenium.WebDriver;

/**
 * Indica si el navegador tiene abierto un cuadro de diálogo de JavaScript (alert, confirm o prompt).
 * Si lo hay, lo cierra para no dejar bloqueado el navegador.
 */
public class JavaScriptAlert {

    private JavaScriptAlert() {
    }

    public static Question<Boolean> isPresent() {
        return Question.about("si se abrió un alert de JavaScript").answeredBy(actor -> {
            WebDriver driver = BrowseTheWeb.as(actor).getDriver();
            try {
                driver.switchTo().alert().dismiss();
                return true;
            } catch (NoAlertPresentException e) {
                return false;
            }
        });
    }
}
