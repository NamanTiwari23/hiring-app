# PowerShell script to install JDK 17 and Maven automatically
# Run this script as Administrator

Write-Host "=== Installing JDK 17 and Maven ===" -ForegroundColor Green

# Create installation directories
$installDir = "C:\Program Files\Java"
$mavenDir = "C:\Program Files\Apache\maven"
$tempDir = "$env:TEMP\java-maven-install"

# Create directories if they don't exist
if (!(Test-Path $installDir)) {
    New-Item -ItemType Directory -Path $installDir -Force
}
if (!(Test-Path $mavenDir)) {
    New-Item -ItemType Directory -Path $mavenDir -Force
}
if (!(Test-Path $tempDir)) {
    New-Item -ItemType Directory -Path $tempDir -Force
}

Write-Host "Downloading JDK 17..." -ForegroundColor Yellow

# Multiple JDK URLs to try (fallback options)
$jdkUrls = @(
    "https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.10%2B7/OpenJDK17U-jdk_x64_windows_hotspot_17.0.10_7.zip",
    "https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.9%2B9/OpenJDK17U-jdk_x64_windows_hotspot_17.0.9_9.zip",
    "https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.8%2B7/OpenJDK17U-jdk_x64_windows_hotspot_17.0.8_7.zip"
)

$jdkZip = "$tempDir\jdk17.zip"
$jdkDownloaded = $false

foreach ($jdkUrl in $jdkUrls) {
    try {
        Write-Host "Trying URL: $jdkUrl" -ForegroundColor Cyan
        Invoke-WebRequest -Uri $jdkUrl -OutFile $jdkZip -UseBasicParsing
        Write-Host "JDK 17 downloaded successfully!" -ForegroundColor Green
        $jdkDownloaded = $true
        break
    } catch {
        Write-Host "Failed to download from $jdkUrl : $($_.Exception.Message)" -ForegroundColor Yellow
        continue
    }
}

if (-not $jdkDownloaded) {
    Write-Host "All JDK download attempts failed. Trying alternative approach..." -ForegroundColor Red
    
    # Try downloading from Microsoft's OpenJDK distribution
    try {
        $msJdkUrl = "https://aka.ms/download-jdk/microsoft-jdk-17.0.10-windows-x64.zip"
        Write-Host "Trying Microsoft OpenJDK: $msJdkUrl" -ForegroundColor Cyan
        Invoke-WebRequest -Uri $msJdkUrl -OutFile $jdkZip -UseBasicParsing
        Write-Host "Microsoft JDK 17 downloaded successfully!" -ForegroundColor Green
        $jdkDownloaded = $true
    } catch {
        Write-Host "Microsoft JDK download also failed: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "Please download JDK 17 manually from: https://adoptium.net/temurin/releases/?version=17" -ForegroundColor Yellow
        exit 1
    }
}

Write-Host "Extracting JDK 17..." -ForegroundColor Yellow
Expand-Archive -Path $jdkZip -DestinationPath $tempDir -Force

# Find the extracted JDK directory
$jdkExtractedDir = Get-ChildItem -Path $tempDir -Directory | Where-Object { $_.Name -like "*jdk*" -or $_.Name -like "*jdk*" } | Select-Object -First 1
if ($jdkExtractedDir) {
    $jdkPath = "$installDir\jdk-17"
    if (Test-Path $jdkPath) {
        Remove-Item $jdkPath -Recurse -Force
    }
    Move-Item $jdkExtractedDir.FullName $jdkPath
    Write-Host "JDK 17 extracted to: $jdkPath" -ForegroundColor Green
} else {
    Write-Host "Failed to find extracted JDK directory" -ForegroundColor Red
    exit 1
}

Write-Host "Downloading Maven..." -ForegroundColor Yellow

# Multiple Maven URLs to try
$mavenUrls = @(
    "https://archive.apache.org/dist/maven/maven-3/3.9.6/binaries/apache-maven-3.9.6-bin.zip",
    "https://archive.apache.org/dist/maven/maven-3/3.9.5/binaries/apache-maven-3.9.5-bin.zip",
    "https://archive.apache.org/dist/maven/maven-3/3.9.4/binaries/apache-maven-3.9.4-bin.zip"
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

# Set environment variables
$javaHome = "$jdkPath"
$mavenHome = "$mavenPath"

# Set JAVA_HOME
[Environment]::SetEnvironmentVariable("JAVA_HOME", $javaHome, [EnvironmentVariableTarget]::Machine)

# Set MAVEN_HOME
[Environment]::SetEnvironmentVariable("MAVEN_HOME", $mavenHome, [EnvironmentVariableTarget]::Machine)

# Add to PATH
$currentPath = [Environment]::GetEnvironmentVariable("PATH", [EnvironmentVariableTarget]::Machine)
$javaBin = "$javaHome\bin"
$mavenBin = "$mavenHome\bin"

if ($currentPath -notlike "*$javaBin*") {
    $newPath = "$currentPath;$javaBin"
    [Environment]::SetEnvironmentVariable("PATH", $newPath, [EnvironmentVariableTarget]::Machine)
}

if ($currentPath -notlike "*$mavenBin*") {
    $currentPath = [Environment]::GetEnvironmentVariable("PATH", [EnvironmentVariableTarget]::Machine)
    $newPath = "$currentPath;$mavenBin"
    [Environment]::SetEnvironmentVariable("PATH", $newPath, [EnvironmentVariableTarget]::Machine)
}

Write-Host "Environment variables set successfully!" -ForegroundColor Green

# Clean up temporary files
Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "=== Installation Complete! ===" -ForegroundColor Green
Write-Host "Please restart your PowerShell/Command Prompt to use the new environment variables." -ForegroundColor Yellow
Write-Host "After restart, you can verify the installation with:" -ForegroundColor Cyan
Write-Host "  java -version" -ForegroundColor White
Write-Host "  mvn -version" -ForegroundColor White

# Test the installation in current session
$env:JAVA_HOME = $javaHome
$env:MAVEN_HOME = $mavenHome
$env:PATH = "$env:PATH;$javaBin;$mavenBin"

Write-Host "`nTesting installation in current session..." -ForegroundColor Yellow
try {
    $javaVersion = & "$javaBin\java.exe" -version 2>&1
    Write-Host "Java version: $javaVersion" -ForegroundColor Green
} catch {
    Write-Host "Java test failed: $($_.Exception.Message)" -ForegroundColor Red
}

try {
    $mavenVersion = & "$mavenBin\mvn.cmd" -version 2>&1
    Write-Host "Maven version: $mavenVersion" -ForegroundColor Green
} catch {
    Write-Host "Maven test failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nInstallation script completed!" -ForegroundColor Green
