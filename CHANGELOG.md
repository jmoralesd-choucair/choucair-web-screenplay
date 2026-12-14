# Changelog

Todas las versiones relevantes del proyecto se documentan en este archivo.
Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y versionamiento `MAYOR.MENOR.FIX`.

## [1.5.0] - 2026-12-14

### Agregado
- Feature `login-security.feature` (`@authentication @security`): inyección SQL, XSS, caracteres especiales, unicode/emoji, solo espacios, textos de 500 caracteres, contraseñas maliciosas con usuario válido, campo contraseña oculto y acceso directo a `/inventory.html` sin sesión.
- Questions `JavaScriptAlert`, `InjectedElements`, `PasswordFieldType` y `CurrentUrl`; Tasks `OpenProtectedPage` y `TypePassword`; utilidad `Payloads` (marcadores `<texto de 500 caracteres>` y `<solo espacios>`) y `SecurityStepDefinitions`.
- `-Dparallel.threads=N` en `build.gradle`: activa la ejecución paralela de Cucumber (estrategia `fixed`, N hilos) con un navegador por escenario; valida que N sea un entero positivo.
- `start.sh` y `start.ps1`: preguntas interactivas (headless, paralelo, hilos) y opciones `--paralelo`/`--parallel`, `--secuencial`, `--hilos N`/`--threads N` y `--sin-preguntas`/`-y`/`--yes`; línea de resumen `Configuración: ...`.
- Configuraciones de IntelliJ "Pruebas @security (seguridad)" y "Pruebas en paralelo (3 navegadores)".
- README: ejecución con enfoque Windows (CMD y PowerShell), secciones "Pruebas de seguridad del login" y "Ejecución en paralelo", preguntas del script y solución de problemas en Windows.

### Cambiado
- `ParameterDefinitions`: el escenario de actores se libera en `@After` (`OnStage.drawTheCurtain()`) para que cada hilo use su propio navegador.
- El resumen de `start` muestra escenarios (antes mostraba casos de Serenity) y el enlace al reporte funciona también en PowerShell sobre Linux/macOS.
- Versión del proyecto 1.5.0.

## [1.4.1] - 2026-12-13

### Corregido
- `start.sh` y `start.ps1` fuerzan un locale UTF-8 en Linux y macOS cuando el sistema usa POSIX/C: Gradle fallaba en `clean` al borrar reportes con tildes en el nombre.
- Versión del proyecto 1.4.1.

## [1.4.0] - 2026-12-13

### Agregado
- Scripts `start.sh`, `start.ps1` y `start.bat`: un solo comando prepara Java, ejecuta la suite y abre el reporte; opciones `--tags`, `--headless`, `--no-open` y `--help`. Solo se reutiliza Amazon Corretto 21+; si no, se usa la caché `~/.choucair/jdk/corretto-21` o se descarga Corretto 21 sin permisos de administrador.
- Credenciales abiertas a extensión: interfaz `CredentialsSource` con `EnvironmentCredentials` (`SAUCE_PASSWORD` / `-Dsauce.password`), `SerenityConfigCredentials` (`credentials.password`) y `CredentialsSources.current()`.
- Interacción `EnterSecret`: la contraseña se enmascara en el reporte Serenity.
- Capturas del reporte en `docs/evidencias/` y resumen de ejecución actualizado.

### Cambiado
- Se elimina la contraseña fija de `Constants`; el valor por defecto vive solo en `serenity.conf`.
- README: "Inicio rápido: un solo comando" y sección "Credenciales y datos sensibles".
- `.gitattributes` con fin de línea para `.ps1`; versión del proyecto 1.4.0.

## [1.3.0] - 2026-12-13

### Cambiado
- Workflow `ci.yml`: único disparador `workflow_dispatch` (se eliminan `push`, `pull_request` y `schedule`), pensado para ejecutarse desde un fork.
- `headless` se toma directamente de la entrada (por defecto `true`) y `tags` vacío no genera argumentos vacíos para `gradlew`; validado con actionlint y shellcheck.
- README: sección "Ejecutar el pipeline en GitHub (fork)"; se retira el texto de ejecución en push y diaria y se aclara que el badge refleja el repositorio original.
- Versión del proyecto 1.3.0.

## [1.2.0] - 2026-12-03

### Agregado
- Plugin `org.gradle.toolchains.foojay-resolver-convention` 1.0.0 y toolchain Java 21 con vendor Amazon Corretto: Gradle descarga el JDK si falta.
- Al terminar `aggregate` se imprime en consola el enlace `file:///…/target/site/serenity/index.html`.
- Sección "Inicio rápido (3 pasos)" y solución de problemas en el README.

### Cambiado
- Configuraciones de IntelliJ en `.run/`: "▶ Ejecutar todas las pruebas" (`clean test`) como principal, más headless, @smoke, @authentication, @purchase y @cart, con nombres en español; se retiró la configuración `aggregate` por redundante.
- Versión del proyecto 1.2.0.

## [1.1.0] - 2026-12-01

### Cambiado
- Los pasos `Dado` (precondiciones) usan `actor.wasAbleTo(...)`; `Cuando` mantiene `attemptsTo` y `Entonces` `should(seeThat(...))` / `Ensure`. El hook `@Before` conserva `OnStage.setTheStage(new OnlineCast())`.
- Configuración de Serenity consolidada en `src/test/resources/serenity.conf` (capturas, encoding UTF-8, Chrome y entornos); `serenity.properties` queda solo con `serenity.project.name`, porque el plugin de Gradle no muestra el nombre del proyecto en el reporte sin él.
- Capturas de pantalla `AFTER_EACH_STEP` en lugar de `FOR_EACH_ACTION`.
- Workflow de CI: `workflow_dispatch` con entradas `tags` (vacío = todas) y `headless` (por defecto `true`), paso "Información del ambiente", ejecución con `--no-daemon` y filtro de tags solo si se informa.

### Agregado
- Tabla "Dependencias" en el README con el propósito de cada dependencia (todas verificadas como usadas; no se eliminó ninguna) y sección de ejecución manual del workflow.

## [1.0.0] - 2026-12-01

### Agregado
- `README.md` completo: descripción, stack, estructura, prerrequisitos, ejecución en Linux, macOS y Windows, tags, reportes, CI y versionamiento.
- Configuraciones compartidas de IntelliJ en `.run/*.run.xml` (todas las pruebas, headless, por tag y `aggregate`).
- Evidencia de ejecución de referencia en `docs/evidencias/resumen-ejecucion.txt`.

## [0.5.0] - 2026-12-01

### Agregado
- Workflow `.github/workflows/ci.yml` de GitHub Actions: `push` y `pull_request` a `main`, ejecución manual y cron diario.
- Ejecución en `ubuntu-latest` con Corretto 21, Gradle y Chrome en modo headless (`-Dheadless.mode=true`).
- Resumen de resultados en `$GITHUB_STEP_SUMMARY` y publicación del reporte Serenity como artefacto.

### Cambiado
- La tarea `aggregate` se ejecuta siempre al finalizar `test`, también cuando hay pruebas fallidas.

## [0.4.0] - 2026-12-01

### Agregado
- Feature `cart.feature` (`@cart`): agregar productos con contador, eliminar desde catálogo y desde carrito, carrito vacío y ordenamiento por precio (menor a mayor y mayor a menor).
- Tasks `RemoveProductFromCart` y `SortProducts`; modelo `SortOrder`.

## [0.3.0] - 2026-12-01

### Agregado
- Feature `purchase.feature` (`@purchase`): compra E2E de dos productos con validación del carrito, del subtotal del resumen y del mensaje *Thank you for your order!*; esquema de checkout con datos incompletos.
- Tasks `AddProductsToCart`, `OpenCart`, `Checkout` (inicio y diligenciamiento de datos) y `FinishPurchase`.
- Questions `ProductsInCart`, `OrderSubtotal`, `ConfirmationMessage`, `ProductPrices` y `CartBadge`.
- UI `CartPage`, `CheckoutInformationPage`, `CheckoutOverviewPage`, `CheckoutCompletePage`; modelo `CustomerInformation` y `DataTableType` asociado.

## [0.2.0] - 2026-12-01

### Agregado
- Feature `authentication.feature` (`@authentication`): login exitoso, usuario bloqueado, credenciales inválidas (esquema con ejemplos) y logout.
- Tasks `Login`, `Logout`; Questions `PageTitle`, `ErrorMessage`; UI `LoginPage`, `InventoryPage`, `HeaderMenu`.
- Modelo `Credentials` y utilidades `Constants` / `TestData`.

### Eliminado
- Feature base de disponibilidad, reemplazada por los escenarios de autenticación.

## [0.1.0] - 2026-12-01

### Agregado
- Proyecto Gradle 9.3.1 (DSL Groovy, wrapper incluido) con toolchain Java 21 (Amazon Corretto).
- Dependencias Serenity BDD 5.4.2 (core, cucumber, screenplay, screenplay-webdriver, ensure), Cucumber, JUnit Platform Suite, AssertJ y SLF4J.
- Configuración de Serenity (`serenity.conf`, `serenity.properties`) con Chrome y modo headless configurable.
- Runner `CucumberTestSuite`, definición de `Cast`/`OnStage` y feature base de disponibilidad.
- Archivos de soporte: `.gitignore`, `.gitattributes`, `.editorconfig`.
