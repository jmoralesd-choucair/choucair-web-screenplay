package co.com.choucair.saucedemo.questions;

import net.serenitybdd.screenplay.Question;
import net.serenitybdd.screenplay.abilities.BrowseTheWeb;

/**
 * URL que muestra actualmente el navegador.
 */
public class CurrentUrl {

    private CurrentUrl() {
    }

    public static Question<String> ofTheBrowser() {
        return Question.about("la URL actual").answeredBy(
                actor -> BrowseTheWeb.as(actor).getDriver().getCurrentUrl());
    }
}
