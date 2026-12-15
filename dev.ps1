# Lance tout l'environnement de dev en une commande : Postgres + back Spring Boot + appli Flutter.
#   .\dev.ps1            -> appli dans Chrome, fenêtre au format téléphone
#   .\dev.ps1 -Android   -> appli dans l'émulateur Android (wildex_pixel par défaut)
# Ctrl+C (ou "q" dans Flutter) arrête l'appli ET le back.
param(
    [switch]$Android,
    [string]$Emulator = 'wildex_pixel'
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot

# 1. Docker (Postgres tourne dedans)
docker info *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Démarrage de Docker Desktop...' -ForegroundColor Yellow
    Start-Process "$env:ProgramFiles\Docker\Docker\Docker Desktop.exe"
    do { Start-Sleep 3; docker info *> $null } until ($LASTEXITCODE -eq 0)
}

# 2. Back (démarre Postgres tout seul via compose.yaml), logs dans services/backend/backend.log
Write-Host 'Démarrage du back sur http://localhost:8080 ...' -ForegroundColor Cyan
$backendLog = Join-Path $root 'services\backend\backend.log'
$backend = Start-Process -FilePath (Join-Path $root 'services\backend\gradlew.bat') -ArgumentList '-q', '--console=plain', 'bootRun' `
    -WorkingDirectory (Join-Path $root 'services\backend') -RedirectStandardOutput $backendLog -RedirectStandardError "$backendLog.err" `
    -NoNewWindow -PassThru

try {
    # 3. Émulateur Android si demandé (en parallèle du démarrage du back)
    if ($Android) {
        $adb = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
        if (-not ((& $adb devices) -match 'emulator-\d+\s+device')) {
            Write-Host "Démarrage de l'émulateur $Emulator ..." -ForegroundColor Cyan
            flutter emulators --launch $Emulator | Out-Null
            & $adb wait-for-device
            while ((& $adb shell getprop sys.boot_completed 2>$null) -notmatch '1') { Start-Sleep 2 }
        }
    }

    # 4. On attend que le back réponde
    while ($true) {
        if ($backend.HasExited) { throw "Le back s'est arrêté, voir $backendLog" }
        try { Invoke-RestMethod http://localhost:8080/actuator/health -TimeoutSec 2 | Out-Null; break } catch { Start-Sleep 2 }
    }
    Write-Host 'Back prêt.' -ForegroundColor Green

    # 5. Appli Flutter (premier plan : r = hot reload, R = restart, q = quitter)
    Push-Location (Join-Path $root 'apps\mobile')
    try {
        flutter pub get | Out-Null
        if ($Android) {
            flutter run -d emulator
        } else {
            flutter run -d chrome --web-browser-flag=--window-size=430,932
        }
    } finally { Pop-Location }
} finally {
    Write-Host 'Arrêt du back...' -ForegroundColor Yellow
    # /T : tue aussi la JVM lancée par Gradle. try/catch : le back a pu déjà s'arrêter tout seul.
    try { taskkill /PID $backend.Id /T /F 2>&1 | Out-Null } catch { }
    # Le démon Gradle lance l'appli Spring à part : on libère aussi le port 8080.
    Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue |
        ForEach-Object { Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue }
}
