<#
.SYNOPSIS
  Inicio rápido: prepara Java, ejecuta las pruebas y abre el reporte Serenity.
.DESCRIPTION
  Uso: .\start.ps1 [-Tags "<expresión>"] [-Headless] [-NoOpen] [-Help]
  También acepta la forma --tags, --headless, --no-open y --help (la usa start.bat).
.PARAMETER Tags
  Filtra por tags de Cucumber, p. ej. "@smoke" o "@smoke and @cart".
.PARAMETER Headless
  Navegador oculto (por defecto visible; sin pantalla en Linux se activa solo).
.PARAMETER NoOpen
  No abrir el reporte al terminar.
.PARAMETER Help
  Muestra la ayuda.
#>
[CmdletBinding()]
param(
    [string]$Tags = '',
    [switch]$Headless,
    [switch]$NoOpen,
    [switch]$Help,
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Rest
)

$ErrorActionPreference = 'Stop'
$ProjectName = 'choucair-web-screenplay'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path

# Windows PowerShell 5.1 no define $IsWindows: se asume Windows.
if (Test-Path variable:IsWindows) { $OnWindows = [bool]$IsWindows } else { $OnWindows = $true }
if (Test-Path variable:IsMacOS) { $OnMac = [bool]$IsMacOS } else { $OnMac = $false }
if (-not $OnWindows -and -not $OnMac) { $OnLinux = $true } else { $OnLinux = $false }

# Locale UTF-8 (Linux/macOS): con un locale POSIX/C, Gradle falla al borrar reportes con tildes.
if (-not $OnWindows) {
    $loc = $env:LC_ALL
    if (-not $loc) { $loc = $env:LC_CTYPE }
    if (-not $loc) { $loc = $env:LANG }
    if ("$loc" -notmatch '(?i)utf-?8') {
        if ($IsMacOS) { $env:LC_ALL = 'en_US.UTF-8' } else { $env:LC_ALL = 'C.UTF-8' }
    }
}

function Show-Usage {
    Write-Host @'
Uso: .\start.ps1 [opciones]

Prepara Java (descarga Amazon Corretto 21 si hace falta), ejecuta las pruebas
y abre el reporte Serenity. Solo requiere Git para clonar el proyecto.

Opciones:
  -Tags "<expresión>"   Filtra por tags de Cucumber (también --tags), p. ej. "@smoke and @cart"
  -Headless             Navegador oculto (también --headless); sin pantalla se activa solo
  -NoOpen               No abrir el reporte al terminar (también --no-open)
  -Help                 Muestra esta ayuda (también --help)
'@
}

# Acepta la forma --opcion para que start.bat reenvíe los argumentos igual que start.sh.
$i = 0
$restArgs = @($Rest | Where-Object { $_ -ne $null })
while ($i -lt $restArgs.Count) {
    $arg = $restArgs[$i]
    switch -Regex ($arg) {
        '^--tags$' {
            if (($i + 1) -ge $restArgs.Count -or [string]::IsNullOrEmpty($restArgs[$i + 1])) {
                Write-Host 'Error: --tags requiere una expresión.'
                exit 2
            }
            $Tags = $restArgs[$i + 1]
            $i += 2
            continue
        }
        '^--tags=(.+)$' { $Tags = $Matches[1]; $i++; continue }
        '^--headless$' { $Headless = [switch]$true; $i++; continue }
        '^--no-open$' { $NoOpen = [switch]$true; $i++; continue }
        '^(--help|-h)$' { $Help = [switch]$true; $i++; continue }
        default {
            Write-Host "Opción no reconocida: $arg"
            Write-Host ''
            Show-Usage
            exit 2
        }
    }
}

if ($Help) { Show-Usage; exit 0 }

try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch { Write-Verbose 'TLS 1.2 no configurable' }
$ProgressPreference = 'SilentlyContinue'

function Get-ProjectVersion {
    $line = Select-String -Path (Join-Path $Root 'build.gradle') -Pattern "^version\s*=\s*['""]([^'""]+)['""]" | Select-Object -First 1
    if ($line) { return $line.Matches[0].Groups[1].Value }
    return '?'
}

Write-Host '=============================================='
Write-Host " $ProjectName v$(Get-ProjectVersion)"
Write-Host ' Serenity BDD + Screenplay + Cucumber'
Write-Host '=============================================='

$HomeDir = [Environment]::GetFolderPath('UserProfile')
if ([string]::IsNullOrEmpty($HomeDir)) { $HomeDir = $env:HOME }
$JdkCache = Join-Path (Join-Path (Join-Path $HomeDir '.choucair') 'jdk') 'corretto-21'
$JavaExe = 'java'
if ($OnWindows) { $JavaExe = 'java.exe' }
$PathSep = [IO.Path]::PathSeparator

# Devuelve $true si el ejecutable indicado es Amazon Corretto 21 o superior
# (build.gradle exige toolchain vendor Amazon; otros JDK se ignoran).
function Test-Java([string]$Exe) {
    if (-not $Exe) { return $false }
    if (-not (Test-Path -LiteralPath $Exe)) {
        $cmd = Get-Command $Exe -ErrorAction SilentlyContinue
        if (-not $cmd) { return $false }
        $Exe = $cmd.Source
    }
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = (& $Exe -version 2>&1 | ForEach-Object { "$_" }) -join "`n"
    } catch {
        return $false
    } finally {
        $ErrorActionPreference = $previous
    }
    if ($out -notmatch '(?i)corretto') { return $false }
    if ($out -match 'version "(\d+)') { return ([int]$Matches[1] -ge 21) }
    return $false
}

function Install-Jdk {
    if ($OnWindows) {
        $url = 'https://corretto.aws/downloads/latest/amazon-corretto-21-x64-windows-jdk.zip'
        $ext = 'zip'
    } else {
        if ($OnMac) { $os = 'macos' } else { $os = 'linux' }
        $machine = (& uname -m).Trim()
        if ($machine -eq 'x86_64' -or $machine -eq 'amd64') { $arch = 'x64' }
        elseif ($machine -eq 'aarch64' -or $machine -eq 'arm64') { $arch = 'aarch64' }
        else { throw "Arquitectura no soportada: $machine" }
        $url = "https://corretto.aws/downloads/latest/amazon-corretto-21-$arch-$os-jdk.tar.gz"
        $ext = 'tar.gz'
    }
    $cacheParent = Split-Path -Parent $JdkCache
    New-Item -ItemType Directory -Force -Path $cacheParent | Out-Null
    $tmp = Join-Path $cacheParent ('tmp.' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    try {
        $archive = Join-Path $tmp "jdk.$ext"
        Write-Host 'Amazon Corretto 21+ no encontrado. Descargando Amazon Corretto 21 (una sola vez)...'
        Write-Host "  $url"
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $archive
        Write-Host 'Extrayendo...'
        $extract = Join-Path $tmp 'x'
        New-Item -ItemType Directory -Force -Path $extract | Out-Null
        if ($ext -eq 'zip') {
            Expand-Archive -LiteralPath $archive -DestinationPath $extract -Force
        } else {
            & tar -xzf $archive -C $extract
            if ($LASTEXITCODE -ne 0) { throw 'No se pudo extraer el JDK.' }
        }
        if ($OnMac) {
            $found = Get-ChildItem -Path $extract -Recurse -Directory -Filter Home |
                Where-Object { $_.Parent.Name -eq 'Contents' } | Select-Object -First 1
        } else {
            $found = Get-ChildItem -Path $extract -Directory | Select-Object -First 1
        }
        if (-not $found -or -not (Test-Path (Join-Path (Join-Path $found.FullName 'bin') $JavaExe))) {
            throw 'El archivo descargado no contiene un JDK válido.'
        }
        if (Test-Path $JdkCache) { Remove-Item -Recurse -Force $JdkCache }
        Move-Item -LiteralPath $found.FullName -Destination $JdkCache
        Write-Host "Java instalado en $JdkCache"
    } finally {
        Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
    }
}

function Use-Jdk([string]$JavaHome) {
    $env:JAVA_HOME = $JavaHome
    $env:PATH = (Join-Path $JavaHome 'bin') + $PathSep + $env:PATH
}

function Initialize-Java {
    $cachedJava = Join-Path (Join-Path $JdkCache 'bin') $JavaExe
    if ($env:JAVA_HOME -and (Test-Java (Join-Path (Join-Path $env:JAVA_HOME 'bin') $JavaExe))) {
        Write-Host "Java: usando JAVA_HOME ($env:JAVA_HOME)"
    } elseif (Test-Java $JavaExe) {
        Write-Host "Java: usando el del PATH ($((Get-Command $JavaExe).Source))"
    } elseif (Test-Java $cachedJava) {
        Write-Host "Java: usando la caché $JdkCache"
        Use-Jdk $JdkCache
    } else {
        Install-Jdk
        Use-Jdk $JdkCache
    }
}

try {
    Initialize-Java
} catch {
    Write-Host "No fue posible preparar Java: $($_.Exception.Message)"
    exit 1
}

# Navegador: sin pantalla (Linux) se fuerza headless.
$HeadlessMode = [bool]$Headless
$HeadlessForced = $false
if (-not $HeadlessMode -and $OnLinux -and -not $env:DISPLAY -and -not $env:WAYLAND_DISPLAY) {
    $HeadlessMode = $true
    $HeadlessForced = $true
    Write-Host 'Aviso: no hay pantalla disponible; se ejecuta en modo headless.'
}

function Test-Chrome {
    foreach ($name in 'google-chrome', 'google-chrome-stable', 'chromium', 'chromium-browser', 'chrome') {
        if (Get-Command $name -ErrorAction SilentlyContinue) { return $true }
    }
    if ($OnWindows) {
        $candidates = @(
            (Join-Path $env:ProgramFiles 'Google\Chrome\Application\chrome.exe'),
            (Join-Path ${env:ProgramFiles(x86)} 'Google\Chrome\Application\chrome.exe'),
            (Join-Path $env:LOCALAPPDATA 'Google\Chrome\Application\chrome.exe')
        )
        foreach ($c in $candidates) { if ($c -and (Test-Path $c)) { return $true } }
    }
    if ($OnMac -and ((Test-Path '/Applications/Google Chrome.app') -or (Test-Path '/Applications/Chromium.app'))) { return $true }
    return $false
}
if (-not (Test-Chrome)) {
    Write-Host 'Aviso: no se encontró Chrome/Chromium; Selenium Manager descargará Chrome for Testing automáticamente.'
}

Set-Location $Root
$serenityDir = Join-Path (Join-Path (Join-Path $Root 'target') 'site') 'serenity'
# Evita resúmenes de ejecuciones anteriores.
Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path $serenityDir 'summary.txt'), (Join-Path $serenityDir 'index.html')
$gradleArgs = @('clean', 'test', '--no-daemon', "-Dheadless.mode=$($HeadlessMode.ToString().ToLower())")
if (-not [string]::IsNullOrEmpty($Tags)) { $gradleArgs += "-Dcucumber.filter.tags=$Tags" }

if ($OnWindows) {
    $wrapper = Join-Path $Root 'gradlew.bat'
} else {
    $wrapper = Join-Path $Root 'gradlew'
    & chmod +x $wrapper
}

Write-Host "Ejecutando: gradlew $($gradleArgs -join ' ')"
$sw = [Diagnostics.Stopwatch]::StartNew()
$ErrorActionPreference = 'Continue'
& $wrapper @gradleArgs
$status = $LASTEXITCODE
$ErrorActionPreference = 'Stop'
$sw.Stop()

$report = Join-Path (Join-Path (Join-Path (Join-Path $Root 'target') 'site') 'serenity') 'index.html'
$summaryFile = Join-Path (Join-Path (Join-Path (Join-Path $Root 'target') 'site') 'serenity') 'summary.txt'

Write-Host ''
Write-Host '=============================================='
Write-Host ' Resumen'
Write-Host '=============================================='
if (Test-Path $summaryFile) {
    $text = Get-Content -Raw $summaryFile
    $total = 0; $passed = 0; $failed = 0
    if ($text -match 'Number of test cases:\s*(\d+)') { $total = [int]$Matches[1] }
    if ($text -match 'Passed:\s*(\d+)') { $passed = [int]$Matches[1] }
    foreach ($label in 'Failed', 'Failed with errors', 'Compromised') {
        if ($text -match "(?m)^${label}:\s*(\d+)") { $failed += [int]$Matches[1] }
    }
    Write-Host "Casos: $total | Aprobados: $passed | Fallidos: $failed"
} else {
    Write-Host 'No se encontró summary.txt; revise la salida de Gradle.'
}
if (Test-Path $report) {
    $uri = ([Uri](Resolve-Path $report).Path).AbsoluteUri
    Write-Host "Reporte: $uri"
}
Write-Host ('Tiempo total: {0} min {1} s' -f [int][Math]::Floor($sw.Elapsed.TotalMinutes), $sw.Elapsed.Seconds)
if ($status -eq 0) { Write-Host 'Resultado: OK' } else { Write-Host "Resultado: FALLÓ (código $status)" }

if (-not $NoOpen -and -not $HeadlessForced -and (Test-Path $report)) {
    try {
        if ($OnWindows) { Start-Process $report }
        elseif ($OnMac) { & open $report }
        else { & xdg-open $report 2>&1 | Out-Null }
    } catch {
        Write-Host "No se pudo abrir el reporte automáticamente: $report"
    }
}

exit $status
