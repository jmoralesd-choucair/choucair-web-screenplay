package co.com.choucair.saucedemo.utils;

/**
 * Resuelve los marcadores de los features que no pueden escribirse literalmente en Gherkin
 * (textos muy largos o solo espacios, que Gherkin recortaría).
 */
public final class Payloads {

    public static final String LONG_TEXT_MARKER = "<texto de 500 caracteres>";
    public static final String ONLY_SPACES_MARKER = "<solo espacios>";

    private static final int LONG_TEXT_LENGTH = 500;
    private static final int SPACES_LENGTH = 8;

    private Payloads() {
    }

    public static String resolve(String value) {
        if (LONG_TEXT_MARKER.equals(value)) {
            return "A".repeat(LONG_TEXT_LENGTH);
        }
        if (ONLY_SPACES_MARKER.equals(value)) {
            return " ".repeat(SPACES_LENGTH);
        }
        return value;
    }
}
