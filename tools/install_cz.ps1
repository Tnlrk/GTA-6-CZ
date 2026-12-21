param(
    [switch]$Uninstall,
    [switch]$Reconfigure,
    [switch]$Update
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.Windows.Forms

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$ConfigPath = Join-Path $RepoRoot "install_config.json"
$VicexPath = Join-Path $PSScriptRoot "vicerpf\vicerpf.exe"
$ReleaseDir = Join-Path $RepoRoot "release"
$FallbackModDir = Join-Path $RepoRoot "mod_cz"
$ModName = "GTA6 CZ"
$GitHubLatestApi = "https://api.github.com/repos/Tnlrk/GTA-6-CZ/releases/latest"

function Pause-Exit([int]$Code = 0) {
    Write-Host ""
    Read-Host "Stiskni Enter pro zavření okna" | Out-Null
    exit $Code
}

function Select-FolderDialog([string]$Description, [string]$InitialPath = "") {
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = $Description
    $dialog.ShowNewFolderButton = $true
    if ($InitialPath -and (Test-Path $InitialPath)) {
        $dialog.SelectedPath = $InitialPath
    }
    $result = $dialog.ShowDialog()
    if ($result -eq [System.Windows.Forms.DialogResult]::OK -and $dialog.SelectedPath) {
        return $dialog.SelectedPath
    }
    return $null
}

function Find-DefaultGameDir {
    $candidates = @(
        "E:\Hry\Grand Theft Auto VI\game",
        "D:\Hry\Grand Theft Auto VI\game",
        "C:\Hry\Grand Theft Auto VI\game",
        "E:\Games\Grand Theft Auto VI\game",
        "D:\Games\Grand Theft Auto VI\game",
        "C:\Games\Grand Theft Auto VI\game",
        "E:\GTA VI\game",
        "D:\GTA VI\game",
        "E:\gta\game"
    )
    foreach ($c in $candidates) {
        if (Test-Path (Join-Path $c "game_scarlett_master.exe")) {
            return $c
        }
    }
    return $null
}

function Find-DefaultModsDir([string]$GameDir = "") {
    $candidates = @()
    if ($GameDir) {
        $parent = Split-Path -Parent $GameDir
        if ($parent) {
            $candidates += (Join-Path $parent "vodka-win64\mods")
            $candidates += (Join-Path $parent "vodka\mods")
        }
    }
    $candidates += "E:\Hry\Grand Theft Auto VI\vodka-win64\mods"
    $candidates += "E:\gta\VODKA\mods"
    $candidates += (Join-Path $env:LOCALAPPDATA "victory\mods")
    $candidates += (Join-Path $env:LOCALAPPDATA "larp\mods")
    $candidates += (Join-Path $env:LOCALAPPDATA "darner\mods")

    foreach ($c in $candidates) {
        if ($c -and (Test-Path $c)) {
            return $c
        }
    }
    # Fallback: detect standalone VODKA folder beside game even if mods\ doesn't exist yet
    if ($GameDir) {
        $parent = Split-Path -Parent $GameDir
        if ($parent) {
            foreach ($sub in @("vodka-win64", "vodka")) {
                $vd = Join-Path $parent $sub
                if ((Test-Path (Join-Path $vd "vodka.exe")) -or (Test-Path (Join-Path $vd "vodka-launcher.exe"))) {
                    return (Join-Path $vd "mods")
                }
            }
        }
    }
    return $null
}

function Normalize-ModsDir([string]$Path) {
    if (-not $Path) { return $Path }
    if ((Test-Path (Join-Path $Path "vodka.exe")) -or (Test-Path (Join-Path $Path "vodka-launcher.exe"))) {
        $autoMods = Join-Path $Path "mods"
        Write-Host "[INFO] Vybral jsi složku VODKA Launcheru - použiji podsložku '$autoMods'." -ForegroundColor Cyan
        return $autoMods
    }
    return $Path
}

function Confirm-Or-PickFolder([string]$Label, [string]$Detected, [string]$DialogDesc, [switch]$RequireGameExe, [switch]$IsModsDir) {
    $selected = $null
    if ($Detected) {
        Write-Host ""
        Write-Host "Nalezena $Label :" -ForegroundColor Cyan
        Write-Host "  $Detected" -ForegroundColor White
        $ans = Read-Host "Enter = použít tuto složku | N = vybrat jinou v okně"
        if ([string]::IsNullOrWhiteSpace($ans) -or $ans.Trim().ToUpper() -eq "A" -or $ans.Trim().ToUpper() -eq "Y") {
            $selected = $Detected
        }
    }
    if (-not $selected) {
        Write-Host ""
        Write-Host "Otevírám okno pro výběr: $Label ..." -ForegroundColor Yellow
        $init = if ($Detected -and (Test-Path $Detected)) { $Detected } elseif ($Detected) { Split-Path -Parent $Detected } else { "" }
        $selected = Select-FolderDialog -Description $DialogDesc -InitialPath $init
    }
    if (-not $selected) {
        Write-Host "[ZRUŠENO] Nebyla vybrána žádná složka." -ForegroundColor Red
        Pause-Exit 1
    }
    if ($RequireGameExe -and -not (Test-Path (Join-Path $selected "game_scarlett_master.exe"))) {
        $nested = Join-Path $selected "game"
        if (Test-Path (Join-Path $nested "game_scarlett_master.exe")) {
            $selected = $nested
        } else {
            Write-Host "[CHYBA] Ve složce '$selected' nebyl nalezen soubor game_scarlett_master.exe." -ForegroundColor Red
            Write-Host "Vyber prosím složku hry, ve které je přímo game_scarlett_master.exe." -ForegroundColor Yellow
            Pause-Exit 1
        }
    }
    if ($IsModsDir) {
        $selected = Normalize-ModsDir $selected
        if (-not (Test-Path $selected)) {
            New-Item -Path $selected -ItemType Directory -Force | Out-Null
            Write-Host "[INFO] Vytvořena složka '$selected'." -ForegroundColor Cyan
        }
    }
    return $selected
}

function Parse-ZipVersion([string]$Name) {
    if ($Name -match '^GTA6_CZ_v(\d+(?:\.\d+)*)\.zip$') {
        $parts = $Matches[1].Split('.')
        while ($parts.Count -lt 4) { $parts += '0' }
        return [version]($parts -join '.')
    }
    return [version]'0.0.0.0'
}

function Get-LocalPackagePath {
    if (Test-Path $ReleaseDir) {
        $zips = Get-ChildItem -Path $ReleaseDir -Filter "GTA6_CZ_v*.zip" -File |
            Where-Object { $_.Name -match '^GTA6_CZ_v\d+(?:\.\d+)*\.zip$' } |
            Sort-Object { Parse-ZipVersion $_.Name } -Descending
        if ($zips -and $zips.Count -gt 0) {
            return $zips[0].FullName
        }
    }
    if (Test-Path (Join-Path $FallbackModDir "vicerpf-mod.json")) {
        return $FallbackModDir
    }
    return $null
}

function Download-LatestReleaseZip([string]$CurrentLocalPath = "") {
    try {
        Write-Host "Kontroluji nejnovější verzi na GitHub Releases..." -ForegroundColor Cyan
        $headers = @{ "User-Agent" = "GTA6-CZ-Installer" }
        $rel = Invoke-RestMethod -Uri $GitHubLatestApi -Headers $headers -TimeoutSec 20
        $asset = $rel.assets | Where-Object { $_.name -match '^GTA6_CZ_v\d+(?:\.\d+)*\.zip$' } | Select-Object -First 1
        if (-not $asset) {
            Write-Host "[INFO] V posledním vydání na GitHubu nebyl nalezen balíček GTA6_CZ_v*.zip." -ForegroundColor Yellow
            return $CurrentLocalPath
        }
        if (-not (Test-Path $ReleaseDir)) {
            New-Item -Path $ReleaseDir -ItemType Directory -Force | Out-Null
        }
        $targetPath = Join-Path $ReleaseDir $asset.name
        if ($CurrentLocalPath -and (Test-Path $CurrentLocalPath)) {
            $localVer = Parse-ZipVersion (Split-Path -Leaf $CurrentLocalPath)
            $remoteVer = Parse-ZipVersion $asset.name
            if ($localVer -ge $remoteVer -and (Test-Path $targetPath)) {
                Write-Host "Lokální balíček ($($asset.name)) je aktuální." -ForegroundColor Green
                return $targetPath
            }
        }
        Write-Host "Stahuji $($asset.name) z GitHub Releases..." -ForegroundColor Cyan
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $targetPath -Headers $headers -UseBasicParsing
        Write-Host "Staženo do $targetPath" -ForegroundColor Green
        return $targetPath
    } catch {
        Write-Host "[WARN] Nepodařilo se zkontrolovat/stáhnout verzi z GitHubu: $($_.Exception.Message)" -ForegroundColor Yellow
        return $CurrentLocalPath
    }
}

Write-Host "=====================================================" -ForegroundColor Cyan
if ($Uninstall) {
    Write-Host "   GTA 6 CZ - Odinstalace češtiny" -ForegroundColor Cyan
} else {
    Write-Host "   GTA 6 CZ - Instalace / aktualizace češtiny" -ForegroundColor Cyan
}
Write-Host "=====================================================" -ForegroundColor Cyan

if (-not (Test-Path $VicexPath)) {
    Write-Host "[CHYBA] Chybí nástroj $VicexPath." -ForegroundColor Red
    Pause-Exit 1
}

$gameDir = $null
$modsDir = $null

if (-not $Reconfigure -and (Test-Path $ConfigPath)) {
    try {
        $cfg = Get-Content -Path $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($cfg.gameDir -and (Test-Path (Join-Path $cfg.gameDir "game_scarlett_master.exe")) -and $cfg.modsDir -and (Test-Path $cfg.modsDir)) {
            $gameDir = $cfg.gameDir
            $modsDir = $cfg.modsDir
            Write-Host ""
            Write-Host "Používám uložené cesty z install_config.json:" -ForegroundColor Green
            Write-Host "  Hra:  $gameDir"
            Write-Host "  Mods: $modsDir"
            Write-Host "  (Pro změnu složek smaž soubor install_config.json.)" -ForegroundColor DarkGray
        }
    } catch {
        Write-Host "[INFO] Uložený install_config.json se nepodařilo načíst, vybereme složky znovu." -ForegroundColor Yellow
    }
}

if (-not $gameDir -or -not $modsDir) {
    $detectedGame = Find-DefaultGameDir
    $gameDir = Confirm-Or-PickFolder -Label "složka se hrou (s game_scarlett_master.exe)" -Detected $detectedGame -DialogDesc "Vyber složku se hrou GTA VI (tu, kde je game_scarlett_master.exe)" -RequireGameExe

    $detectedMods = Find-DefaultModsDir -GameDir $gameDir
    $modsDir = Confirm-Or-PickFolder -Label "složka mods tvého portu (VODKA, LARP, VIctory nebo darner)" -Detected $detectedMods -DialogDesc "Vyber složku mods tvého portu (např. vodka-win64\mods, victory\mods, larp\mods nebo darner\mods)" -IsModsDir

    $cfgObj = [ordered]@{
        gameDir = $gameDir
        modsDir = $modsDir
    }
    $cfgJson = $cfgObj | ConvertTo-Json -Depth 2
    [System.IO.File]::WriteAllText($ConfigPath, $cfgJson, [System.Text.UTF8Encoding]::new($false))
    Write-Host ""
    Write-Host "Cesty uloženy do install_config.json (příště už se tě na ně nezeptám)." -ForegroundColor Green
}

function Wait-ForGameClosed {
    while ($true) {
        $running = Get-Process -Name "game_scarlett_master*","vodka*" -ErrorAction SilentlyContinue
        if (-not $running) {
            break
        }
        $names = ($running | Select-Object -ExpandProperty ProcessName -Unique) -join ", "
        Write-Host ""
        Write-Host "[UPOZORNĚNÍ] Hra nebo VODKA Launcher právě běží ($names)." -ForegroundColor Yellow
        Write-Host "Zavři prosím hru i launcher, jinak nepůjde zapsat soubory modu." -ForegroundColor Yellow
        $ans = Read-Host "Stiskni Enter po zavření hry (nebo napiš K pro ukončení instalátoru)"
        if ($ans -and $ans.Trim().ToUpper() -eq "K") {
            Write-Host "[ZRUŠENO] Instalace byla ukončena uživatelem." -ForegroundColor Red
            Pause-Exit 1
        }
    }
}

if ($Uninstall) {
    Wait-ForGameClosed
    Write-Host ""
    Write-Host "Odinstalovávám '$ModName'..." -ForegroundColor Yellow
    & $VicexPath mod uninstall $gameDir $ModName --mods $modsDir
    $rc = $LASTEXITCODE
    if ($rc -eq 0) {
        Write-Host ""
        Write-Host "HOTOVO! Čeština byla odinstalována." -ForegroundColor Green
    } else {
        Write-Host ""
        Write-Host "[CHYBA] Odinstalace skončila s kódem $rc." -ForegroundColor Red
    }
    Pause-Exit $rc
}

# Ensure mod loader DLL is present
$loaderDll = Join-Path $modsDir "vicerpf_mods.dll"
if (-not (Test-Path $loaderDll)) {
    Write-Host ""
    Write-Host "Ve složce '$modsDir' chybí mod loader (vicerpf_mods.dll)." -ForegroundColor Yellow
    Write-Host "Stahuji a instaluji vicerpf_mods.dll přes vicerpf..." -ForegroundColor Cyan
    & $VicexPath mod loader --mods $modsDir --yes
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[CHYBA] Nepodařilo se nainstalovat vicerpf_mods.dll (kód $LASTEXITCODE)." -ForegroundColor Red
        Pause-Exit $LASTEXITCODE
    }
}

$pkg = Get-LocalPackagePath
if ($Update -or -not $pkg) {
    $pkg = Download-LatestReleaseZip -CurrentLocalPath $pkg
}
if (-not $pkg) {
    Write-Host "[CHYBA] Nebyl nalezen žádný balíček češtiny (ani lokálně, ani na GitHub Releases)." -ForegroundColor Red
    Pause-Exit 1
}

Wait-ForGameClosed

Write-Host ""
Write-Host "Instaluji balíček:" -ForegroundColor Cyan
Write-Host "  $pkg" -ForegroundColor White
Write-Host ""
Write-Host "Tip: Při úplně prvním spuštění si vicerpf jednorázově projde soubory hry" -ForegroundColor DarkGray
Write-Host "     (cca 2-4 minuty). Okno prosím nezavírej - příště už to bude ~10 s!" -ForegroundColor DarkGray
Write-Host ""

& $VicexPath mod install $gameDir $pkg --mods $modsDir
$rc = $LASTEXITCODE

if ($rc -eq 0) {
    Write-Host ""
    Write-Host "=====================================================" -ForegroundColor Green
    Write-Host "   HOTOVO! Čeština byla úspěšně nainstalována." -ForegroundColor Green
    Write-Host "   Jazyk hry nech anglicky. Pokud používáš VODKA" -ForegroundColor Green
    Write-Host "   Launcher, otevři Mods, klikni na Refresh a ověř," -ForegroundColor Green
    Write-Host "   že je vicerpf_mods.dll zapnutý." -ForegroundColor Green
    Write-Host "=====================================================" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "[CHYBA] Instalace skončila s kódem $rc." -ForegroundColor Red
    Write-Host "Zkontroluj, že hra právě neběží a že máš místo na disku." -ForegroundColor Yellow
}

Pause-Exit $rc
