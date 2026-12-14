package co.com.choucair.saucedemo.tasks;

import co.com.choucair.saucedemo.utils.Constants;
import net.serenitybdd.screenplay.Performable;
import net.serenitybdd.screenplay.Task;
import net.serenitybdd.screenplay.actions.Open;

public class OpenProtectedPage {

    private OpenProtectedPage() {
    }

    /** Navega directamente a la página de productos sin haber iniciado sesión. */
    public static Performable inventoryWithoutLogin() {
        return Task.where("{0} abre directamente la página de productos sin iniciar sesión",
                Open.url(Constants.BASE_URL + Constants.INVENTORY_PATH));
    }
}
