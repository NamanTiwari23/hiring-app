# PowerShell script to download and install Maven only
# Run this script as Administrator

Write-Host "=== Downloading and Installing Maven Only ===" -ForegroundColor Green

# Create installation directories
$mavenDir = "C:\Program Files\Apache\maven"
$tempDir = "$env:TEMP\maven-install"

# Create directories if they don't exist
if (!(Test-Path $mavenDir)) {
    New-Item -ItemType Directory -Path $mavenDir -Force
}
if (!(Test-Path $tempDir)) {
    New-Item -ItemType Directory -Path $tempDir -Force
}

Write-Host "Downloading Maven..." -ForegroundColor Yellow

# Multiple Maven URLs to try
$mavenUrls = @(
    "https://archive.apache.org/dist/maven/maven-3/3.9.6/binaries/apache-maven-3.9.6-bin.zip",
    "https://archive.apache.org/dist/maven/maven-3/3.9.5/binaries/apache-maven-3.9.5-bin.zip",
    "https://archive.apache.org/dist/maven/maven-3/3.9.4/binaries/apache-maven-3.9.4-bin.zip",
    "https://archive.apache.org/dist/maven/maven-3/3.9.3/binaries/apache-maven-3.9.3-bin.zip",
    "https://archive.apache.org/dist/maven/maven-3/3.9.2/binaries/apache-maven-3.9.2-bin.zip"
)

$mavenZip = "$tempDir\maven.zip"
$mavenDownloaded = $false

foreach ($mavenUrl in $mavenUrls) {
    try {
        Write-Host "Trying Maven URL: $mavenUrl" -ForegroundColor Cyan
        Invoke-WebRequest -Uri $mavenUrl -OutFile $mavenZip -UseBasicParsing
        Write-Host "Maven downloaded successfully!" -ForegroundColor Green
        $mavenDownloaded = $true
        break
    } catch {
        Write-Host "Failed to download from $mavenUrl : $($_.Exception.Message)" -ForegroundColor Yellow
        continue
    }
}

if (-not $mavenDownloaded) {
    Write-Host "All Maven download attempts failed." -ForegroundColor Red
    Write-Host "Please download Maven manually from: https://maven.apache.org/download.cgi" -ForegroundColor Yellow
    exit 1
}

Write-Host "Extracting Maven..." -ForegroundColor Yellow
Expand-Archive -Path $mavenZip -DestinationPath $tempDir -Force

# Find the extracted Maven directory
$mavenExtractedDir = Get-ChildItem -Path $tempDir -Directory | Where-Object { $_.Name -like "*maven*" } | Select-Object -First 1
if ($mavenExtractedDir) {
    $mavenPath = "$mavenDir\apache-maven-3.9.6"
    if (Test-Path $mavenPath) {
        Remove-Item $mavenPath -Recurse -Force
    }
    Move-Item $mavenExtractedDir.FullName $mavenPath
    Write-Host "Maven extracted to: $mavenPath" -ForegroundColor Green
} else {
    Write-Host "Failed to find extracted Maven directory" -ForegroundColor Red
    exit 1
}

Write-Host "Setting up environment variables..." -ForegroundColor Yellow

# Set MAVEN_HOME
$mavenHome = "$mavenPath"
[Environment]::SetEnvironmentVariable("MAVEN_HOME", $mavenHome, [EnvironmentVariableTarget]::Machine)

# Add to PATH
$currentPath = [Environment]::GetEnvironmentVariable("PATH", [EnvironmentVariableTarget]::Machine)
$mavenBin = "$mavenHome\bin"

if ($currentPath -notlike "*$mavenBin*") {
    $newPath = "$currentPath;$mavenBin"
    [Environment]::SetEnvironmentVariable("PATH", $newPath, [EnvironmentVariableTarget]::Machine)
}

Write-Host "Environment variables set successfully!" -ForegroundColor Green

# Clean up temporary files
Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "=== Maven Installation Complete! ===" -ForegroundColor Green
Write-Host "Please restart your PowerShell/Command Prompt to use Maven." -ForegroundColor Yellow
Write-Host "After restart, you can verify the installation with:" -ForegroundColor Cyan
Write-Host "  mvn -version" -ForegroundColor White

# Test the installation in current session
$env:MAVEN_HOME = $mavenHome
$env:PATH = "$env:PATH;$mavenBin"

Write-Host "`nTesting Maven installation in current session..." -ForegroundColor Yellow
try {
    $mavenVersion = & "$mavenBin\mvn.cmd" -version 2>&1
    Write-Host "Maven version: $mavenVersion" -ForegroundColor Green
} catch {
    Write-Host "Maven test failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nMaven installation script completed!" -ForegroundColor Green

