#!/usr/bin/env bash
# Inicio rápido: prepara Java, ejecuta las pruebas y abre el reporte Serenity.
# Uso: ./start.sh [--tags "<expresión>"] [--headless] [--paralelo|--secuencial] [--hilos N]
#                 [--sin-preguntas] [--no-open] [--help]
set -u

# Locale UTF-8: con un locale POSIX/C, Gradle falla al borrar reportes con tildes en el nombre.
case "${LC_ALL:-${LC_CTYPE:-${LANG:-}}}" in
  *[Uu][Tt][Ff]-8*|*[Uu][Tt][Ff]8*) ;;
  *) if [ "$(uname -s)" = "Darwin" ]; then export LC_ALL=en_US.UTF-8; else export LC_ALL=C.UTF-8; fi ;;
esac

PROJECT_NAME="choucair-web-screenplay"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JDK_CACHE="${HOME}/.choucair/jdk/corretto-21"
REPORT="${ROOT}/target/site/serenity/index.html"

DEFAULT_THREADS=3
MAX_THREADS=16

TAGS=""
HEADLESS="false"
HEADLESS_SET="false"
HEADLESS_FORCED="false"
NO_OPEN="false"
PARALLEL=""          # "", "true" o "false": vacío = decidir (preguntar o valor por defecto)
THREADS=""           # vacío = decidir
ASSUME_YES="false"

usage() {
    cat <<'HELP'
Uso: ./start.sh [opciones]

Prepara Java (descarga Amazon Corretto 21 si hace falta), ejecuta las pruebas
y abre el reporte Serenity. Solo requiere Git para clonar el proyecto.

Opciones:
  --tags "<expresión>"  Filtra por tags de Cucumber, p. ej. "@smoke" o "@smoke and @cart"
  --headless            Navegador oculto (por defecto visible; sin pantalla se activa solo)
  --paralelo            Ejecuta los escenarios en paralelo, un navegador por hilo (alias --parallel)
  --secuencial          Ejecuta un escenario tras otro (1 hilo)
  --hilos N             Cantidad de hilos/navegadores en paralelo, de 1 a 16 (alias --threads N);
                        por defecto 3. Con N > 1 implica --paralelo
  --sin-preguntas       No hacer preguntas interactivas; usa los valores por defecto
                        (alias -y, --yes). Es el modo de CI y de las terminales sin teclado
  --no-open             No abrir el reporte al terminar
  --help                Muestra esta ayuda

Preguntas interactivas (solo en una terminal, si el valor no se pasó por opción):
  ¿Ejecutar en modo headless (sin abrir el navegador)? [s/N]
  ¿Ejecutar en paralelo? [S/n]
  ¿Cuántos hilos? [3]

Ejemplos:
  ./start.sh                              Pregunta las opciones y ejecuta todo
  ./start.sh -y --headless --paralelo     Sin preguntas, 3 navegadores ocultos en paralelo
  ./start.sh -y --hilos 4 --tags "@security"
HELP
}

# Valida un número de hilos (entero de 1 a MAX_THREADS) y lo guarda en THREADS/PARALLEL.
set_threads() {
    case "$1" in
        '' | *[!0-9]*)
            echo "Error: la cantidad de hilos debe ser un entero de 1 a ${MAX_THREADS} (recibido: '$1')." >&2
            return 1
            ;;
    esac
    if [ "$1" -lt 1 ] || [ "$1" -gt "$MAX_THREADS" ]; then
        echo "Error: la cantidad de hilos debe estar entre 1 y ${MAX_THREADS} (recibido: '$1')." >&2
        return 1
    fi
    THREADS="$((10#$1))"
    if [ -z "$PARALLEL" ]; then
        if [ "$THREADS" -gt 1 ]; then PARALLEL="true"; else PARALLEL="false"; fi
    fi
    return 0
}

while [ $# -gt 0 ]; do
    case "$1" in
        --tags)
            if [ $# -lt 2 ] || [ -z "$2" ]; then
                echo "Error: --tags requiere una expresión." >&2
                exit 2
            fi
            TAGS="$2"
            shift 2
            ;;
        --tags=*)
            TAGS="${1#--tags=}"
            shift
            ;;
        --headless)
            HEADLESS="true"
            HEADLESS_SET="true"
            shift
            ;;
        --paralelo | --parallel)
            PARALLEL="true"
            shift
            ;;
        --secuencial)
            PARALLEL="false"
            THREADS="1"
            shift
            ;;
        --hilos | --threads)
            if [ $# -lt 2 ]; then
                echo "Error: $1 requiere un número entero de 1 a ${MAX_THREADS}." >&2
                exit 2
            fi
            set_threads "$2" || exit 2
            shift 2
            ;;
        --hilos=* | --threads=*)
            set_threads "${1#*=}" || exit 2
            shift
            ;;
        --sin-preguntas | -y | --yes)
            ASSUME_YES="true"
            shift
            ;;
        --no-open)
            NO_OPEN="true"
            shift
            ;;
        --help | -h)
            usage
            exit 0
            ;;
        *)
            echo "Opción no reconocida: $1" >&2
            echo >&2
            usage >&2
            exit 2
            ;;
    esac
done

# ---- Preguntas interactivas -------------------------------------------------
# Devuelve "true" o "false" en ANSWER. $1 = pregunta, $2 = valor por defecto (true|false).
ask_yes_no() {
    local prompt="$1" default="$2" reply
    while true; do
        printf '%s ' "$prompt"
        if ! read -r reply; then
            reply=""
        fi
        case "$reply" in
            "") ANSWER="$default"; return 0 ;;
            [sS] | [sS][iI] | sí | Sí | sÍ | SÍ | [yY] | [yY][eE][sS]) ANSWER="true"; return 0 ;;
            [nN] | [nN][oO]) ANSWER="false"; return 0 ;;
            *) echo "  Responda s (sí) o n (no)." ;;
        esac
    done
}

# Devuelve el número en ANSWER. $1 = pregunta, $2 = valor por defecto.
ask_threads() {
    local prompt="$1" default="$2" reply
    while true; do
        printf '%s ' "$prompt"
        if ! read -r reply; then
            reply=""
        fi
        [ -z "$reply" ] && reply="$default"
        case "$reply" in
            '' | *[!0-9]*) ;;
            *)
                if [ "$reply" -ge 1 ] && [ "$reply" -le "$MAX_THREADS" ]; then
                    ANSWER="$((10#$reply))"
                    return 0
                fi
                ;;
        esac
        echo "  Escriba un entero de 1 a ${MAX_THREADS}."
    done
}

no_display() {
    [ "$(uname -s)" = "Linux" ] && [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]
}

INTERACTIVE="false"
if [ "$ASSUME_YES" != "true" ] && [ -t 0 ] && [ -t 1 ]; then
    INTERACTIVE="true"
fi

if [ "$INTERACTIVE" = "true" ]; then
    if [ "$HEADLESS_SET" != "true" ] && ! no_display; then
        ask_yes_no "¿Ejecutar en modo headless (sin abrir el navegador)? [s/N]" "false"
        HEADLESS="$ANSWER"
    fi
    if [ -z "$PARALLEL" ]; then
        ask_yes_no "¿Ejecutar en paralelo? [S/n]" "true"
        PARALLEL="$ANSWER"
    fi
    if [ "$PARALLEL" = "true" ] && [ -z "$THREADS" ]; then
        ask_threads "¿Cuántos hilos? [${DEFAULT_THREADS}]" "$DEFAULT_THREADS"
        THREADS="$ANSWER"
    fi
fi

# Valores finales (sin preguntas: secuencial y 1 hilo, salvo que se pidan por opción).
if [ -z "$PARALLEL" ]; then PARALLEL="false"; fi
if [ "$PARALLEL" = "true" ] && [ -z "$THREADS" ]; then THREADS="$DEFAULT_THREADS"; fi
if [ "$PARALLEL" != "true" ]; then THREADS="1"; fi
if [ "$PARALLEL" = "true" ] && [ "$THREADS" -le 1 ]; then PARALLEL="false"; THREADS="1"; fi

project_version() {
    sed -n "s/^version *= *['\"]\([^'\"]*\)['\"].*/\1/p" "${ROOT}/build.gradle" | head -n 1
}

echo "=============================================="
echo " ${PROJECT_NAME} v$(project_version)"
echo " Serenity BDD + Screenplay + Cucumber"
echo "=============================================="

# Devuelve 0 si el ejecutable indicado es Amazon Corretto 21 o superior
# (build.gradle exige toolchain vendor Amazon; otros JDK se ignoran).
java_ok() {
    local bin="$1" out major
    [ -x "$bin" ] || return 1
    out="$("$bin" -version 2>&1)" || return 1
    printf '%s\n' "$out" | grep -qi 'corretto' || return 1
    major="$(printf '%s\n' "$out" | sed -n 's/.*version "\([0-9]*\)[."].*/\1/p' | head -n 1)"
    [ -n "$major" ] && [ "$major" -ge 21 ] 2>/dev/null
}

download_jdk() {
    local os arch url tmp archive found
    case "$(uname -s)" in
        Linux) os="linux" ;;
        Darwin) os="macos" ;;
        *)
            echo "Sistema operativo no soportado por start.sh: $(uname -s). En Windows use start.bat." >&2
            return 1
            ;;
    esac
    case "$(uname -m)" in
        x86_64 | amd64) arch="x64" ;;
        aarch64 | arm64) arch="aarch64" ;;
        *)
            echo "Arquitectura no soportada: $(uname -m)" >&2
            return 1
            ;;
    esac
    url="https://corretto.aws/downloads/latest/amazon-corretto-21-${arch}-${os}-jdk.tar.gz"

    mkdir -p "$(dirname "$JDK_CACHE")" || return 1
    tmp="$(mktemp -d "$(dirname "$JDK_CACHE")/tmp.XXXXXX")" || return 1
    archive="${tmp}/jdk.tar.gz"

    echo "Amazon Corretto 21+ no encontrado. Descargando Amazon Corretto 21 (una sola vez)..."
    echo "  ${url}"
    if command -v curl >/dev/null 2>&1; then
        curl -fL --retry 3 --progress-bar -o "$archive" "$url" || { rm -rf "$tmp"; return 1; }
    elif command -v wget >/dev/null 2>&1; then
        wget -O "$archive" "$url" || { rm -rf "$tmp"; return 1; }
    else
        echo "Se necesita curl o wget para descargar Java." >&2
        rm -rf "$tmp"
        return 1
    fi

    echo "Extrayendo..."
    mkdir "${tmp}/x"
    tar -xzf "$archive" -C "${tmp}/x" || { rm -rf "$tmp"; return 1; }
    if [ "$os" = "macos" ]; then
        found="$(find "${tmp}/x" -maxdepth 3 -type d -path '*/Contents/Home' | head -n 1)"
    else
        found="$(find "${tmp}/x" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
    fi
    if [ -z "$found" ] || [ ! -x "${found}/bin/java" ]; then
        echo "El archivo descargado no contiene un JDK válido." >&2
        rm -rf "$tmp"
        return 1
    fi
    rm -rf "$JDK_CACHE"
    mv "$found" "$JDK_CACHE" || { rm -rf "$tmp"; return 1; }
    rm -rf "$tmp"
    echo "Java instalado en ${JDK_CACHE}"
}

setup_java() {
    if [ -n "${JAVA_HOME:-}" ] && java_ok "${JAVA_HOME}/bin/java"; then
        echo "Java: usando JAVA_HOME (${JAVA_HOME})"
    elif command -v java >/dev/null 2>&1 && java_ok "$(command -v java)"; then
        echo "Java: usando el del PATH ($(command -v java))"
    elif java_ok "${JDK_CACHE}/bin/java"; then
        echo "Java: usando la caché ${JDK_CACHE}"
        export JAVA_HOME="$JDK_CACHE"
        export PATH="${JAVA_HOME}/bin:${PATH}"
    else
        download_jdk || { echo "No fue posible preparar Java." >&2; exit 1; }
        export JAVA_HOME="$JDK_CACHE"
        export PATH="${JAVA_HOME}/bin:${PATH}"
    fi
}

setup_java

# Navegador: si no hay pantalla se fuerza headless.
if [ "$HEADLESS" != "true" ] && [ "$(uname -s)" = "Linux" ] \
    && [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
    HEADLESS="true"
    HEADLESS_FORCED="true"
    echo "Aviso: no hay pantalla disponible; se ejecuta en modo headless."
fi

have_chrome() {
    local c
    for c in google-chrome google-chrome-stable chromium chromium-browser chrome; do
        command -v "$c" >/dev/null 2>&1 && return 0
    done
    [ -d "/Applications/Google Chrome.app" ] || [ -d "/Applications/Chromium.app" ]
}
if ! have_chrome; then
    echo "Aviso: no se encontró Chrome/Chromium; Selenium Manager descargará Chrome for Testing automáticamente."
fi

cd "$ROOT" || exit 1
# Evita resúmenes de ejecuciones anteriores.
rm -f "${ROOT}/target/site/serenity/summary.txt" "$REPORT"
chmod +x ./gradlew 2>/dev/null || true

ARGS=(clean test --no-daemon "-Dheadless.mode=${HEADLESS}")
if [ "$PARALLEL" = "true" ]; then
    ARGS+=("-Dparallel.threads=${THREADS}")
fi
if [ -n "$TAGS" ]; then
    ARGS+=("-Dcucumber.filter.tags=${TAGS}")
fi

if [ "$HEADLESS" = "true" ]; then HEADLESS_TXT="Sí"; else HEADLESS_TXT="No"; fi
if [ "$PARALLEL" = "true" ]; then PARALLEL_TXT="Sí (${THREADS} hilos)"; else PARALLEL_TXT="No"; fi
echo "Configuración: headless=${HEADLESS_TXT}, paralelo=${PARALLEL_TXT}"
echo "Ejecutando: ./gradlew ${ARGS[*]}"
START_TS=$(date +%s)
./gradlew "${ARGS[@]}"
STATUS=$?
ELAPSED=$(($(date +%s) - START_TS))

# Resumen leído de target/site/serenity/summary.txt (lo genera la tarea aggregate).
summary() {
    local file="${ROOT}/target/site/serenity/summary.txt" total passed f1 f2 f3
    if [ -f "$file" ]; then
        total="$(sed -n 's/^Number of scenarios: *\([0-9]*\).*/\1/p' "$file")"
        passed="$(sed -n 's/^Passed: *\([0-9]*\).*/\1/p' "$file")"
        f1="$(sed -n 's/^Failed: *\([0-9]*\).*/\1/p' "$file")"
        f2="$(sed -n 's/^Failed with errors: *\([0-9]*\).*/\1/p' "$file")"
        f3="$(sed -n 's/^Compromised: *\([0-9]*\).*/\1/p' "$file")"
        echo "Escenarios: ${total:-?} | Aprobados: ${passed:-?} | Fallidos: $((${f1:-0} + ${f2:-0} + ${f3:-0}))"
    else
        echo "No se encontró summary.txt; revise la salida de Gradle."
    fi
}

echo
echo "=============================================="
echo " Resumen"
echo "=============================================="
summary
if [ -f "$REPORT" ]; then
    echo "Reporte: file://${REPORT}"
fi
echo "Tiempo total: $((ELAPSED / 60)) min $((ELAPSED % 60)) s"
if [ "$STATUS" -eq 0 ]; then
    echo "Resultado: OK"
else
    echo "Resultado: FALLÓ (código ${STATUS})"
fi

# Abrir el reporte salvo --no-open o sin pantalla.
if [ "$NO_OPEN" != "true" ] && [ "$HEADLESS_FORCED" != "true" ] && [ -f "$REPORT" ]; then
    if command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$REPORT" >/dev/null 2>&1 &
    elif command -v open >/dev/null 2>&1; then
        open "$REPORT" >/dev/null 2>&1 &
    fi
fi

exit "$STATUS"
