# install-rustdesk.ps1
# Instalira RustDesk i povezuje ga na server mgrd.duckdns.org.
# Pokrece ga instaliraj-rustdesk.bat (kao Administrator).

$ErrorActionPreference = 'Stop'

# Postavke servera (javni podaci, nista tajno)
$RdConfig = 'Qfi0zc2UmVk90KpN1NUxmeEtWTFlVU2czT3l3R2dmWOFEaPh1Qs90U5h1N5RFMiojI5V2aiwiI0ETMxIjOnJ3buMnbkt2Y1RmLkJ3Zt9yL6AHd0hmI6ISawFmIsIyZy9mLz5GZrNWdk5CZydWbiojI5FGblJnIsIyZy9mLz5GZrNWdk5CZydWbiojI0N3boJye'

# Mora se pokrenuti kao Administrator
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { Write-Host 'Pokreni kao Administrator (desni klik > Run as administrator).' -ForegroundColor Red; Read-Host 'Enter za izlaz'; exit 1 }

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

Write-Host '1/4 Trazim najnoviji RustDesk...'
$rel = Invoke-RestMethod -UseBasicParsing 'https://api.github.com/repos/rustdesk/rustdesk/releases/latest'
$asset = $rel.assets | Where-Object { $_.name -like '*x86_64.msi' } | Select-Object -First 1
if (-not $asset) { throw 'Nije pronadjen RustDesk MSI.' }
$msi = Join-Path $env:TEMP $asset.name

Write-Host "2/4 Preuzimam $($asset.name)..."
Invoke-WebRequest -UseBasicParsing $asset.browser_download_url -OutFile $msi

Write-Host '3/4 Instaliram...'
$p = Start-Process msiexec.exe -Wait -PassThru -ArgumentList "/i `"$msi`" /qn CREATEDESKTOPSHORTCUTS=Y INSTALLPRINTER=N"
if ($p.ExitCode -ne 0) { throw "Instalacija nije uspjela (kod $($p.ExitCode))." }

$rd = "$env:ProgramFiles\RustDesk\rustdesk.exe"
for ($i = 0; $i -lt 30; $i++) {
    $svc = Get-Service -Name RustDesk -ErrorAction SilentlyContinue
    if ($svc -and $svc.Status -eq 'Running') { break }
    Start-Sleep -Seconds 2
}

Write-Host '4/4 Povezujem na server...'
$znakovi = [char[]]'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789'
$lozinka = -join (1..12 | ForEach-Object { $znakovi | Get-Random })
& $rd --config $RdConfig | Out-Null
& $rd --password $lozinka | Out-Null
Start-Sleep -Seconds 5
$id = (& $rd --get-id | Out-String).Trim()

Remove-Item $msi -ErrorAction SilentlyContinue

Write-Host ''
Write-Host '========================================' -ForegroundColor Green
Write-Host ' RustDesk je instaliran.'                 -ForegroundColor Green
Write-Host " ID:      $id"                             -ForegroundColor Yellow
Write-Host " Lozinka: $lozinka"                        -ForegroundColor Yellow
Write-Host ' Procitajte ove podatke tehnicaru.'        -ForegroundColor Green
Write-Host '========================================' -ForegroundColor Green
Read-Host 'Enter za zatvaranje'
