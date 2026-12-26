# Installation directory
$InstallDir = "$env:LocalAppData\NimbaSMS"
$BinaryName = "nimbasms.exe"

# Print banner
Write-Host "╔═══════════════════════════════════════╗"
Write-Host "║       Nimba SMS CLI Installer         ║"
Write-Host "╚═══════════════════════════════════════╝"

# Create installation directory
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null

# Download binary
$ReleaseUrl = "https://github.com/nimbasms/nimbasms-cli/releases/latest/download"
$AssetName = "nimbasms-windows-amd64.exe"
$BinaryPath = Join-Path $InstallDir $BinaryName
$DownloadPath = "$BinaryPath.download"

Write-Host "Downloading Nimba SMS CLI..." -ForegroundColor Yellow
try {
    Invoke-WebRequest -UseBasicParsing -Uri "$ReleaseUrl/$AssetName" -OutFile $DownloadPath
    $Sums = (New-Object Net.WebClient).DownloadString("$ReleaseUrl/SHA256SUMS")
} catch {
    Remove-Item -Force -ErrorAction SilentlyContinue $DownloadPath
    Write-Host "Failed to download CLI binary" -ForegroundColor Red
    exit 1
}

$Line = $Sums -split "`n" | Where-Object { $_.Trim().EndsWith(" $AssetName") } | Select-Object -First 1
$Expected = if ($Line) { ($Line.Trim() -split "\s+")[0] } else { "" }
$Actual = (Get-FileHash -Algorithm SHA256 $DownloadPath).Hash
if (-not $Expected -or $Actual -ne $Expected) {
    Remove-Item -Force $DownloadPath
    Write-Host "Checksum mismatch: nothing was installed" -ForegroundColor Red
    exit 1
}
Move-Item -Force $DownloadPath $BinaryPath

# Add to PATH if not already there
$CurrentPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($CurrentPath -notlike "*$InstallDir*") {
    [Environment]::SetEnvironmentVariable(
        "Path",
        "$CurrentPath;$InstallDir",
        "User"
    )
    $env:Path = "$env:Path;$InstallDir"
}

Write-Host "Nimba SMS CLI has been installed successfully!" -ForegroundColor Green
Write-Host "You can now use the 'nimbasms' command." -ForegroundColor Yellow
Write-Host "Try 'nimbasms --help' for usage information." -ForegroundColor Yellow