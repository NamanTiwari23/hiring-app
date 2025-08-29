# PowerShell script to build the Spring Boot project
# This script sets up environment variables manually and builds the project

Write-Host "=== Building Spring Boot Project ===" -ForegroundColor Green

# Set up Java environment variables manually
$javaHome = "C:\Program Files\Java\jdk-17"
$env:JAVA_HOME = $javaHome
$env:PATH = "$env:PATH;$javaHome\bin"

Write-Host "Java environment set up:" -ForegroundColor Green
Write-Host "JAVA_HOME: $env:JAVA_HOME" -ForegroundColor Cyan

# Test Java
try {
    $javaVersion = java -version 2>&1
    Write-Host "Java version: $javaVersion" -ForegroundColor Green
} catch {
    Write-Host "Java test failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Try to find Maven in common locations
$mavenPaths = @(
    "C:\Program Files\Apache\maven\apache-maven-3.9.6",
    "C:\Program Files\Apache\maven\apache-maven-3.9.5",
    "C:\Program Files\Apache\maven\apache-maven-3.9.4",
    "C:\apache-maven-3.9.6",
    "C:\apache-maven-3.9.5",
    "C:\apache-maven-3.9.4"
)

$mavenFound = $false
foreach ($mavenPath in $mavenPaths) {
    $mavenBin = "$mavenPath\bin\mvn.cmd"
    if (Test-Path $mavenBin) {
        Write-Host "Found Maven at: $mavenPath" -ForegroundColor Green
        $env:MAVEN_HOME = $mavenPath
        $env:PATH = "$env:PATH;$mavenPath\bin"
        $mavenFound = $true
        break
    }
}

if (-not $mavenFound) {
    Write-Host "Maven not found in common locations. Trying to download and install..." -ForegroundColor Yellow
    
    # Create a temporary directory for Maven
    $tempMavenDir = "$env:TEMP\maven-temp"
    if (!(Test-Path $tempMavenDir)) {
        New-Item -ItemType Directory -Path $tempMavenDir -Force
    }
    
    # Download Maven to temp directory
    $mavenUrl = "https://archive.apache.org/dist/maven/maven-3/3.9.6/binaries/apache-maven-3.9.6-bin.zip"
    $mavenZip = "$tempMavenDir\maven.zip"
    
    try {
        Write-Host "Downloading Maven..." -ForegroundColor Yellow
        Invoke-WebRequest -Uri $mavenUrl -OutFile $mavenZip -UseBasicParsing
        Write-Host "Maven downloaded successfully!" -ForegroundColor Green
        
        Write-Host "Extracting Maven..." -ForegroundColor Yellow
        Expand-Archive -Path $mavenZip -DestinationPath $tempMavenDir -Force
        
        # Find the extracted Maven directory
        $mavenExtractedDir = Get-ChildItem -Path $tempMavenDir -Directory | Where-Object { $_.Name -like "*maven*" } | Select-Object -First 1
        if ($mavenExtractedDir) {
            $mavenPath = $mavenExtractedDir.FullName
            $env:MAVEN_HOME = $mavenPath
            $env:PATH = "$env:PATH;$mavenPath\bin"
            Write-Host "Maven extracted to: $mavenPath" -ForegroundColor Green
            $mavenFound = $true
        }
    } catch {
        Write-Host "Failed to download/install Maven: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "Please install Maven manually or run the installation script as Administrator" -ForegroundColor Yellow
        exit 1
    }
}

# Test Maven
try {
    $mavenVersion = mvn -version 2>&1
    Write-Host "Maven version: $mavenVersion" -ForegroundColor Green
} catch {
    Write-Host "Maven test failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "`nBuilding the Spring Boot project..." -ForegroundColor Yellow

# Build the project
try {
    mvn clean package -DskipTests
    Write-Host "`nBuild completed successfully!" -ForegroundColor Green
    
    # Check if JAR file was created
    $jarFile = "target\webhook-sql-solver-1.0.0.jar"
    if (Test-Path $jarFile) {
        Write-Host "JAR file created: $jarFile" -ForegroundColor Green
        $jarSize = (Get-Item $jarFile).Length
        Write-Host "JAR file size: $([math]::Round($jarSize/1MB, 2)) MB" -ForegroundColor Cyan
        
        Write-Host "`nReady to run the application!" -ForegroundColor Green
        Write-Host "To run the application, use: java -jar $jarFile" -ForegroundColor Cyan
    } else {
        Write-Host "JAR file not found at expected location" -ForegroundColor Red
    }
} catch {
    Write-Host "Build failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "`nBuild script completed!" -ForegroundColor Green

