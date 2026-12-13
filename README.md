# choucair-web-screenplay

[![CI](https://github.com/sebasmd-projects/choucair-web-screenplay/actions/workflows/ci.yml/badge.svg)](https://github.com/sebasmd-projects/choucair-web-screenplay/actions/workflows/ci.yml)

> El badge refleja el estado del repositorio original; el pipeline se ejecuta solo de forma manual (ver [Ejecutar el pipeline en GitHub (fork)](#ejecutar-el-pipeline-en-github-fork)).

Automatización de pruebas **web end-to-end** sobre la tienda de demostración [SauceDemo](https://www.saucedemo.com), construida con **Serenity BDD**, el patrón **Screenplay** y **Cucumber** (Gherkin en español).

## Inicio rápido: un solo comando

Único requisito previo: **Git**. No hace falta instalar Java, Gradle ni Chrome a mano.

```bash
git clone https://github.com/sebasmd-projects/choucair-web-screenplay.git
cd choucair-web-screenplay
./start.sh            # Linux / macOS
start.bat             # Windows (también doble clic sobre el archivo)
```

El script prepara Java, ejecuta toda la suite (`gradlew clean test`), imprime un resumen (casos, aprobados, fallidos, ruta del reporte y tiempo) y abre el reporte Serenity. Su código de salida es el de Gradle.

| Opción | Efecto |
|---|---|
| `--tags "@smoke and @cart"` | Filtra por tags de Cucumber (en PowerShell también `-Tags`). |
| `--headless` | Chrome oculto. Por defecto es visible; en Linux sin pantalla (`DISPLAY`/`WAYLAND_DISPLAY`) se activa solo y se avisa. |
| `--no-open` | No abre el reporte al terminar. |
| `--help` | Ayuda en español. |

**Regla de Java**: se reutiliza el de `JAVA_HOME` o del `PATH` **solo si es Amazon Corretto 21 o superior** (el toolchain de `build.gradle` exige vendor Amazon; por ejemplo, un OpenJDK de la distribución se ignora). Cualquier otro JDK se ignora y se usa la caché `~/.choucair/jdk/corretto-21` (Windows: `%USERPROFILE%\.choucair\jdk\corretto-21`); si no existe, se descarga Corretto 21 portable desde `corretto.aws` (sin sudo ni administrador, una sola vez). Si no hay Chrome, Selenium Manager descarga Chrome for Testing automáticamente.

### Alternativa: IntelliJ IDEA

1. **Abrir**: abra la carpeta, pulse *Trust project* y espere la sincronización de Gradle (el JDK Amazon Corretto 21 se descarga solo si falta). En *Gradle JVM* use el JDK del proyecto o el embebido de IntelliJ (17 o superior).
2. **Ejecutar**: elija **▶ Ejecutar todas las pruebas** y pulse *Run*, o en terminal `./gradlew clean test` (Windows: `gradlew.bat clean test`).

**Reporte**: al terminar, la consola imprime `Reporte Serenity: file:///…/target/site/serenity/index.html`. También está en `target/site/serenity/index.html`.

**Problemas frecuentes**

- *Gradle JVM*: en *Settings → Build Tools → Gradle* elija un JDK 17+ (p. ej. *jbr-21* o Corretto 21); Gradle descarga el JDK 21 del proyecto automáticamente.
- *Chrome*: Selenium Manager descarga el chromedriver (y Chrome for Testing si no hay Chrome).
- *Proxy corporativo*: configure `systemProp.https.proxyHost`/`systemProp.https.proxyPort` en `~/.gradle/gradle.properties` (el proyecto no los fija).

## Flujos automatizados

| Feature | Tag | Cobertura |
|---|---|---|
| `authentication.feature` | `@authentication` | Login exitoso, usuario bloqueado, credenciales inválidas (esquema con ejemplos) y logout. |
| `purchase.feature` | `@purchase` | Compra completa: login, dos productos, validación del carrito, datos de envío, subtotal del resumen = suma de precios y mensaje *Thank you for your order!*. Incluye validaciones de datos incompletos. |
| `cart.feature` | `@cart` | Agregar y eliminar productos, contador del carrito, carrito vacío y ordenamiento por precio (bajo a alto y alto a bajo). |

El tag `@smoke` marca los escenarios mínimos de cada flujo.

## Stack tecnológico

| Componente | Versión |
|---|---|
| Java (Amazon Corretto) | 21 |
| Gradle (wrapper, DSL Groovy) | 9.3.1 |
| Serenity BDD (core, cucumber, screenplay, screenplay-webdriver, ensure) | 5.4.2 |
| Plugin `net.serenity-bdd.serenity-gradle-plugin` | 5.4.2 |
| Cucumber (JUnit Platform Engine) | 8.0.4 |
| JUnit Platform Suite (JUnit BOM) | 5.12.2 |
| AssertJ / Hamcrest / SLF4J Simple | 3.27.3 / 3.0 / 2.0.17 |
| Navegador | Google Chrome (el driver lo gestiona Selenium Manager) |

## Dependencias

Todas las dependencias de `build.gradle` se usan realmente (verificado por imports); ninguna es decorativa.

| Dependencia | Propósito |
|---|---|
| `net.serenity-bdd:serenity-core` | Núcleo de Serenity: reportes, gestión del WebDriver y `serenity.conf` (`net.serenitybdd.core.pages`). |
| `net.serenity-bdd:serenity-cucumber` | Integración con Cucumber: plugin `SerenityReporterParallel` que alimenta el reporte. |
| `net.serenity-bdd:serenity-screenplay` | Patrón Screenplay: `Actor`, `Task`, `Question`, `OnStage`, `seeThat`. |
| `net.serenity-bdd:serenity-screenplay-webdriver` | Interacciones web de Screenplay: `Click`, `Enter`, `Target`, `OnlineCast`, `BrowseTheWeb`. |
| `net.serenity-bdd:serenity-ensure` | Aserciones fluidas `Ensure.that(...)` como acción de Screenplay (validación de la pantalla de login). |
| `org.junit:junit-bom` | Alinea las versiones de los artefactos de JUnit Platform. |
| `org.junit.platform:junit-platform-suite` | Permite el runner `@Suite` (`CucumberTestSuite`). |
| `io.cucumber:cucumber-junit-platform-engine` | Motor de Cucumber sobre JUnit Platform; ejecuta los `.feature`. |
| `org.assertj:assertj-core` | Aserciones sobre listas y montos en los step definitions (orden de precios, subtotal). |
| `org.hamcrest:hamcrest` | Matchers (`equalTo`, `contains`, `containsString`) para `seeThat(...)`. |
| `org.slf4j:slf4j-simple` | Binding de SLF4J; sin él Serenity imprime la advertencia *No SLF4J providers* y pierde sus logs. |
| `org.junit.platform:junit-platform-launcher` (runtime) | Requerido por Gradle 9 para lanzar las pruebas con JUnit Platform. |

## Estructura del proyecto

```
choucair-web-screenplay/
├── build.gradle / settings.gradle / gradle.properties
├── serenity.properties               Solo el nombre del proyecto para el reporte (ver Configuración de Serenity)
├── gradlew / gradlew.bat / gradle/wrapper/
├── .github/workflows/ci.yml          Pipeline de GitHub Actions
├── .run/*.run.xml                    Configuraciones de IntelliJ (tareas Gradle)
├── docs/evidencias/                  Resumen de una ejecución de referencia
└── src/test/
    ├── java/co/com/choucair/saucedemo/
    │   ├── runners/                  CucumberTestSuite
    │   ├── stepdefinitions/          Login, Purchase, Cart + ParameterDefinitions (Cast/OnStage)
    │   ├── tasks/                    Login, Logout, AddProductsToCart, RemoveProductFromCart, OpenCart,
    │   │                             Checkout, FinishPurchase, SortProducts, OpenTheApplication
    │   ├── questions/                ErrorMessage, CartBadge, ProductsInCart, OrderSubtotal,
    │   │                             ConfirmationMessage, ProductPrices, PageTitle
    │   ├── userinterfaces/           LoginPage, InventoryPage, HeaderMenu, CartPage,
    │   │                             CheckoutInformationPage, CheckoutOverviewPage, CheckoutCompletePage
    │   ├── models/                   Credentials, CustomerInformation, SortOrder
    │   └── utils/                    Constants, TestData, Prices
    └── resources/
        ├── features/                 authentication.feature, purchase.feature, cart.feature
        ├── serenity.conf             Configuración de Serenity: capturas, encoding, Chrome, headless, URL base y entornos
        ├── junit-platform.properties
        └── cucumber.properties
```

### Patrón Screenplay

- **Actors**: `OnStage` + `OnlineCast`; el actor se resuelve desde el Gherkin con el parámetro `{actor}`.
- **Tasks**: acciones de negocio pequeñas y reutilizables (`Task.where(...)`).
- **Questions**: devuelven valores de la interfaz; las aserciones viven en los *step definitions* (`seeThat`, `Ensure`, AssertJ).
- **User interfaces**: `Target` con localizadores estables (`id`, `data-test`).
- **Modelos**: `Credentials`, `CustomerInformation` y `SortOrder` transportan los datos de prueba (`Esquema del escenario` + `Ejemplos` y `DataTable`).

## Prerrequisitos

- **JDK**: no es obligatorio instalarlo; Gradle descarga **Amazon Corretto 21** automáticamente (plugin `foojay-resolver-convention`) si no lo encuentra. Se requiere acceso a `api.foojay.io` y `corretto.aws`; sin red, instale Corretto 21 manualmente.
- **Git**.
- **IntelliJ IDEA** (Community o Ultimate) con los plugins de Gradle y Cucumber for Java (opcional para resaltar Gherkin).
- **Google Chrome** instalado (Selenium Manager descarga el chromedriver correspondiente).
- Acceso a internet hacia `https://www.saucedemo.com`.

No es necesario instalar Gradle: se usa el wrapper (`gradlew`).

## Abrir el proyecto en IntelliJ IDEA

1. `git clone https://github.com/sebasmd-projects/choucair-web-screenplay.git`
2. En IntelliJ: **File > Open** y seleccionar la carpeta del proyecto (o el archivo `build.gradle`) y confirmar **Open as Project**.
3. En **Settings > Build, Execution, Deployment > Build Tools > Gradle** verificar que *Gradle JVM* sea un JDK 17 o superior (el del proyecto o el embebido de IntelliJ).
4. Esperar la sincronización de Gradle. Las configuraciones de ejecución de `.run/` aparecen en el selector superior (**▶ Ejecutar todas las pruebas**, headless y por tag: @smoke, @authentication, @purchase, @cart).

## Ejecución

### Linux y macOS

```bash
./gradlew clean test                          # navegador visible (headless desactivado por defecto)
./gradlew clean test -Dheadless.mode=true     # sin interfaz gráfica (CI)
```

### Windows (PowerShell o CMD)

```powershell
.\gradlew.bat clean test
.\gradlew.bat clean test -Dheadless.mode=true
```

### Ejecución por tags

El filtro usa expresiones de tags de Cucumber mediante `-Dcucumber.filter.tags`:

```bash
./gradlew clean test -Dcucumber.filter.tags="@smoke"
./gradlew clean test -Dcucumber.filter.tags="@authentication"
./gradlew clean test -Dcucumber.filter.tags="@purchase"
./gradlew clean test -Dcucumber.filter.tags="@cart"
./gradlew clean test -Dcucumber.filter.tags="@smoke and @cart"
./gradlew clean test -Dcucumber.filter.tags="not @smoke"
```

En Windows PowerShell conviene escribir el argumento entre comillas simples: `'-Dcucumber.filter.tags=@smoke'`.

### Configuración de Serenity

Toda la configuración está en `src/test/resources/serenity.conf` (`serenity.take.screenshots = AFTER_EACH_STEP`, encoding UTF-8, Chrome, headless y entornos). `serenity.properties` conserva **únicamente** `serenity.project.name`: se verificó que, sin ese archivo, la tarea `aggregate` del plugin de Gradle no muestra el nombre del proyecto en el reporte.

### Propiedades útiles

| Propiedad | Descripción |
|---|---|
| `-Dheadless.mode=true` | Ejecuta Chrome sin interfaz gráfica. Por defecto está en `false` (ver `serenity.conf`). |
| `-Dcucumber.filter.tags="..."` | Filtra escenarios por tag. |
| `-Denvironment=qa` | Selecciona el bloque `environments` de `serenity.conf`. |
| `-Dwebdriver.driver=firefox` | Cambia de navegador (requiere que esté instalado). |

## Reportes

`./gradlew clean test` genera el reporte de Serenity en:

```
target/site/serenity/index.html
```

Ábralo con cualquier navegador. Incluye resultados por feature, escenario y paso, capturas de pantalla y el resumen de cobertura funcional. El archivo `target/site/serenity/summary.txt` contiene el conteo de escenarios; una ejecución de referencia se conserva en `docs/evidencias/resumen-ejecucion.txt`.

Evidencias (capturas del reporte Serenity de la ejecución de referencia):

![Página principal del reporte](docs/evidencias/reporte-principal.png)

![Detalle de la compra completa](docs/evidencias/reporte-compra.png)

La tarea `aggregate` se ejecuta siempre después de `test`, incluso si algún escenario falla, y al terminar imprime en consola el enlace `file:///…/target/site/serenity/index.html`.

## Credenciales y datos sensibles (SOLID: Abierto/Cerrado)

La contraseña no está en el código. La tarea `Login` depende de la interfaz `CredentialsSource` (`credentialsFor(username)`), por lo que agregar una fuente nueva (p. ej. un gestor de secretos) es crear otra implementación sin modificar la tarea:

| Clase | Fuente |
|---|---|
| `EnvironmentCredentials` | Variable de entorno `SAUCE_PASSWORD` o propiedad `-Dsauce.password`. |
| `SerenityConfigCredentials` | `credentials.password` de `serenity.conf` (valor por defecto `secret_sauce`, contraseña pública de SauceDemo). |
| `CredentialsSources.current()` | Usa el entorno si está definido; si no, `serenity.conf`. |

La interacción `EnterSecret` escribe la contraseña y la enmascara en el reporte (`Ana ingresa la contraseña ••••••`). En los escenarios de credenciales inválidas los datos de ejemplo sí se ven porque están escritos en el propio Gherkin.

## Integración continua

[![CI](https://github.com/sebasmd-projects/choucair-web-screenplay/actions/workflows/ci.yml/badge.svg)](https://github.com/sebasmd-projects/choucair-web-screenplay/actions/workflows/ci.yml) (refleja el repositorio original)

El workflow `.github/workflows/ci.yml` (GitHub Actions) se ejecuta **solo de forma manual** (`workflow_dispatch`): no se dispara con `push`, `pull_request` ni de forma programada.

Pasos: checkout, Corretto 21, Gradle, **Información del ambiente** (`java -version`, `./gradlew --version`, `google-chrome --version`, `uname -a`), pruebas con `--no-daemon`, resumen en `$GITHUB_STEP_SUMMARY` y reporte como artefacto.

### Ejecutar el pipeline en GitHub (fork)

1. **Fork**: en GitHub pulse *Fork* sobre este repositorio y cree la copia en su cuenta.
2. **Habilitar workflows**: en su fork abra la pestaña **Actions** y pulse **I understand my workflows, go ahead and enable them**.
3. **Ejecutar**: elija el workflow **CI** en la lista izquierda, pulse **Run workflow**, complete los parámetros y confirme.
4. **Reporte**: al terminar el run, descargue el artefacto **serenity-report** (sección *Artifacts* al final de la página del run), descomprímalo y abra `index.html`. El resumen de resultados aparece en la misma página del run.

### Parámetros

| Parámetro | Tipo | Por defecto | Descripción |
|---|---|---|---|
| `tags` | texto | vacío (todas) | Expresión de tags de Cucumber, p. ej. `@smoke`, `@purchase`, `@smoke and @cart`. Solo se pasa `-Dcucumber.filter.tags` si no está vacío. |
| `headless` | booleano | `true` | Ejecuta Chrome sin interfaz gráfica. |

El reporte Serenity se publica siempre como artefacto `serenity-report` (`actions/upload-artifact@v4`).

## Versionamiento

Versionamiento semántico `MAYOR.MENOR.FIX`. Cada versión tiene un commit con el formato:

```
MAYOR.MENOR.FIX Título: breve descripción

* cambio
* cambio
```

y un tag anotado `vMAYOR.MENOR.FIX`. El detalle de cada versión está en [CHANGELOG.md](CHANGELOG.md).

| Versión | Contenido |
|---|---|
| 0.1.0 | Estructura base: Gradle 9.3.1, Corretto 21 y Serenity BDD |
| 0.2.0 | Autenticación: flujo de login y logout con Screenplay |
| 0.3.0 | Compra completa: flujo E2E de checkout |
| 0.4.0 | Carrito: agregar, eliminar y ordenar productos |
| 0.5.0 | Integración continua: workflow de GitHub Actions |
| 1.0.0 | Entrega: README, configuraciones IntelliJ y evidencias |
| 1.1.0 | Buenas prácticas: precondiciones `wasAbleTo`, dependencias documentadas, configuración única y pipeline parametrizado |
| 1.2.0 | Inicio rápido: JDK automático, configuraciones de IntelliJ y enlace al reporte |
| 1.3.0 | Pipeline manual: ejecución bajo demanda desde GitHub para forks |
| 1.4.0 | Plug and play: script `start`, credenciales seguras y evidencias |
| 1.4.1 | Locale UTF-8 en los scripts `start` (Linux/macOS) |

## Solución de problemas

- **Chrome no inicia o hay un chromedriver incompatible en el `PATH`**: Selenium Manager usa el driver del `PATH` si existe; elimínelo del `PATH` o actualícelo a la versión de su Chrome.
- **Ejecución como root o en contenedores**: la configuración ya incluye `--no-sandbox` y `--disable-dev-shm-usage`.
- **Nombres con tildes en reportes de Gradle en Linux**: use un locale UTF-8 (`export LC_ALL=C.UTF-8`); `gradle.properties` fija `file.encoding=UTF-8` para el daemon.
