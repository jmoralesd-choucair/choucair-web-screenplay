package co.com.choucair.saucedemo.questions;

import net.serenitybdd.screenplay.Question;
import net.serenitybdd.screenplay.abilities.BrowseTheWeb;
import org.openqa.selenium.JavascriptExecutor;

/**
 * Cuenta los elementos del DOM que serían señal de que un payload XSS se interpretó como HTML:
 * imágenes con src="x", atributos de eventos (onerror, onload...) y scripts que contengan "alert(".
 */
public class InjectedElements {

    private static final String SCRIPT = """
            return document.querySelectorAll(
                "img[src='x'], [onerror], [onload], [onclick], [onmouseover], [onfocus]").length
              + Array.from(document.querySelectorAll('script'))
                    .filter(s => (s.textContent || '').includes('alert(')).length;
            """;

    private InjectedElements() {
    }

    public static Question<Long> count() {
        return Question.about("la cantidad de elementos inyectados en la página").answeredBy(actor -> {
            Object result = ((JavascriptExecutor) BrowseTheWeb.as(actor).getDriver()).executeScript(SCRIPT);
            return ((Number) result).longValue();
        });
    }
}
