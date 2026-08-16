<#
.SYNOPSIS
  Compile the HMS webapp with javac (no Maven needed) and deploy it exploded
  to a local Tomcat 10.1 installation.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\build-deploy.ps1
  powershell -ExecutionPolicy Bypass -File scripts\build-deploy.ps1 -TomcatHome 'C:\apache-tomcat-10.1.44\apache-tomcat-10.1.44' -RestartTomcat
#>
param(
    [string]$TomcatHome = 'C:\apache-tomcat-10.1.44\apache-tomcat-10.1.44',
    [string]$JavaHome = 'C:\Program Files\Java\jdk-25',
    [switch]$RestartTomcat
)
$ErrorActionPreference = 'Stop'

$root  = Split-Path $PSScriptRoot -Parent
$src   = Join-Path $root 'src\main\java'
$res   = Join-Path $root 'src\main\resources'
$web   = Join-Path $root 'src\main\webapp'
$build = Join-Path $root 'build'
$classes = Join-Path $build 'classes'
$exploded = Join-Path $build 'hms'

$javac = Join-Path $JavaHome 'bin\javac.exe'
if (-not (Test-Path $javac)) { $javac = (Get-Command javac).Source }
$servletApi = Join-Path $TomcatHome 'lib\servlet-api.jar'
$libCp = Join-Path $web 'WEB-INF\lib\*'
if (-not (Test-Path $servletApi)) {
    throw "Tomcat servlet-api.jar not found at $servletApi - pass -TomcatHome <your Tomcat 10 folder>"
}

Write-Host "== Clean build folder ==" -ForegroundColor Cyan
if (Test-Path $build) { Remove-Item $build -Recurse -Force }
New-Item -ItemType Directory -Force $classes, $exploded | Out-Null

$sources = Get-ChildItem $src -Recurse -Filter '*.java' | ForEach-Object { $_.FullName }
Write-Host "== Compiling $($sources.Count) Java files (release 17) ==" -ForegroundColor Cyan
& $javac --release 17 -encoding UTF-8 -cp "$servletApi;$libCp" -d $classes $sources
if ($LASTEXITCODE -ne 0) { throw "javac failed with exit code $LASTEXITCODE" }

Write-Host "== Assembling exploded webapp ==" -ForegroundColor Cyan
Copy-Item (Join-Path $web '*') $exploded -Recurse -Force
# NOTE: create WEB-INF\classes first - Copy-Item to a non-existent folder
# would flatten com\hms\... into classes\hms\... and break every class.
$webInfClasses = Join-Path $exploded 'WEB-INF\classes'
New-Item -ItemType Directory -Force $webInfClasses | Out-Null
Copy-Item (Join-Path $classes '*') $webInfClasses -Recurse -Force
# db.properties lives in src/main/resources -> WEB-INF/classes
Copy-Item (Join-Path $res 'db.properties') (Join-Path $exploded 'WEB-INF\classes\db.properties') -Force

# Also build a WAR (handy for submission / manual deploy)
$jarExe = Join-Path (Split-Path $javac) 'jar.exe'
$war = Join-Path $build 'hms.war'
& $jarExe --create --file $war -C $exploded .
Write-Host "WAR created: $war" -ForegroundColor Green

$webapps = Join-Path $TomcatHome 'webapps'
$target = Join-Path $webapps 'hms'
Write-Host "== Deploying to $target ==" -ForegroundColor Cyan
if (Test-Path $target) { Remove-Item $target -Recurse -Force }
Copy-Item $exploded $target -Recurse -Force

if ($RestartTomcat) {
    Write-Host "== Restarting Tomcat ==" -ForegroundColor Cyan
    # startup.bat/shutdown.bat need these; a stale CATALINA_HOME/JAVA_HOME
    # (e.g. a JRE-only JAVA_HOME) would otherwise break or downgrade Tomcat.
    $env:CATALINA_HOME = $TomcatHome
    $env:CATALINA_BASE = $TomcatHome
    if (Test-Path (Join-Path $JavaHome 'bin\java.exe')) { $env:JAVA_HOME = $JavaHome }
    $shutdown = Join-Path $TomcatHome 'bin\shutdown.bat'
    $startup  = Join-Path $TomcatHome 'bin\startup.bat'
    # via cmd so a "Tomcat not running" message cannot abort this script
    if (Test-Path $shutdown) { cmd /c "`"$shutdown`" 2>nul"; Start-Sleep -Seconds 3 }
    & $startup
    Start-Sleep -Seconds 3
}
Write-Host ""
Write-Host "Done. Open: http://localhost:8080/hms/" -ForegroundColor Green
Write-Host "(If Tomcat was already running, restart it so the new classes are picked up.)"
