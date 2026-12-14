package co.com.choucair.saucedemo.stepdefinitions;

import co.com.choucair.saucedemo.models.CustomerInformation;
import io.cucumber.java.After;
import io.cucumber.java.Before;
import io.cucumber.java.DataTableType;
import io.cucumber.java.ParameterType;
import net.serenitybdd.screenplay.Actor;
import net.serenitybdd.screenplay.actors.OnStage;
import net.serenitybdd.screenplay.actors.OnlineCast;

import java.util.Map;

public class ParameterDefinitions {

    @ParameterType("[A-ZÁÉÍÓÚÑ][a-záéíóúñA-Z]+")
    public Actor actor(String name) {
        return OnStage.theActorCalled(name);
    }

    @DataTableType
    public CustomerInformation customerInformation(Map<String, String> row) {
        return new CustomerInformation(
                row.getOrDefault("nombre", ""),
                row.getOrDefault("apellido", ""),
                row.getOrDefault("codigo_postal", ""));
    }

    /**
     * Un escenario = un escenario de actores propio. OnStage guarda el escenario por hilo, así que
     * al ejecutar en paralelo cada hilo tiene su propio reparto y su propio navegador.
     */
    @Before
    public void setTheStage() {
        OnStage.setTheStage(new OnlineCast());
    }

    @After(order = 0)
    public void drawTheCurtain() {
        OnStage.drawTheCurtain();
    }
}
