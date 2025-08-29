# PowerShell script to check and fix Java installation
# Run this script as Administrator

Write-Host "=== Checking Java Installation ===" -ForegroundColor Green

# Check if Java is in PATH
try {
    $javaVersion = java -version 2>&1
    Write-Host "Java is available in PATH:" -ForegroundColor Green
    Write-Host $javaVersion -ForegroundColor Cyan
} catch {
    Write-Host "Java is NOT available in PATH" -ForegroundColor Red
}

# Check if JAVA_HOME is set
$javaHome = [Environment]::GetEnvironmentVariable("JAVA_HOME", [EnvironmentVariableTarget]::Machine)
if ($javaHome) {
    Write-Host "JAVA_HOME is set to: $javaHome" -ForegroundColor Green
    
    # Check if the path exists
    if (Test-Path $javaHome) {
        Write-Host "JAVA_HOME path exists" -ForegroundColor Green
        
        # Check if java.exe exists in bin directory
        $javaBin = "$javaHome\bin\java.exe"
        if (Test-Path $javaBin) {
            Write-Host "Java executable found at: $javaBin" -ForegroundColor Green
            
            # Test the Java installation
            try {
                $javaVersion = & $javaBin -version 2>&1
                Write-Host "Java version from JAVA_HOME:" -ForegroundColor Green
                Write-Host $javaVersion -ForegroundColor Cyan
            } catch {
                Write-Host "Java executable test failed: $($_.Exception.Message)" -ForegroundColor Red
            }
        } else {
            Write-Host "Java executable NOT found at: $javaBin" -ForegroundColor Red
        }
    } else {
        Write-Host "JAVA_HOME path does NOT exist: $javaHome" -ForegroundColor Red
    }
} else {
    Write-Host "JAVA_HOME is NOT set" -ForegroundColor Red
}

# Check common Java installation locations
Write-Host "`nChecking common Java installation locations..." -ForegroundColor Yellow

$commonJavaPaths = @(
    "C:\Program Files\Java\jdk-17",
    "C:\Program Files\Java\jdk-17.0.10",
    "C:\Program Files\Java\jdk-17.0.9",
    "C:\Program Files\Java\jdk-17.0.8",
    "C:\Program Files\Eclipse Adoptium\jdk-17.0.10.7-hotspot",
    "C:\Program Files\Eclipse Adoptium\jdk-17.0.9.9-hotspot",
    "C:\Program Files\Eclipse Adoptium\jdk-17.0.8.7-hotspot"
)

$foundJavaPath = $null
foreach ($path in $commonJavaPaths) {
    if (Test-Path $path) {
        Write-Host "Found Java installation at: $path" -ForegroundColor Green
        $javaBin = "$path\bin\java.exe"
        if (Test-Path $javaBin) {
            Write-Host "Java executable found at: $javaBin" -ForegroundColor Green
            $foundJavaPath = $path
            break
        }
    }
}

if ($foundJavaPath) {
    Write-Host "`nFixing Java environment variables..." -ForegroundColor Yellow
    
    # Set JAVA_HOME
    [Environment]::SetEnvironmentVariable("JAVA_HOME", $foundJavaPath, [EnvironmentVariableTarget]::Machine)
    Write-Host "JAVA_HOME set to: $foundJavaPath" -ForegroundColor Green
    
    # Add to PATH
    $currentPath = [Environment]::GetEnvironmentVariable("PATH", [EnvironmentVariableTarget]::Machine)
    $javaBinPath = "$foundJavaPath\bin"
    
    if ($currentPath -notlike "*$javaBinPath*") {
        $newPath = "$currentPath;$javaBinPath"
        [Environment]::SetEnvironmentVariable("PATH", $newPath, [EnvironmentVariableTarget]::Machine)
        Write-Host "Added Java to PATH: $javaBinPath" -ForegroundColor Green
    } else {
        Write-Host "Java already in PATH" -ForegroundColor Green
    }
    
    # Test the fix
    $env:JAVA_HOME = $foundJavaPath
    $env:PATH = "$env:PATH;$javaBinPath"
    
    try {
        $javaVersion = & "$javaBinPath\java.exe" -version 2>&1
        Write-Host "`nJava test after fix:" -ForegroundColor Green
        Write-Host $javaVersion -ForegroundColor Cyan
    } catch {
        Write-Host "Java test failed after fix: $($_.Exception.Message)" -ForegroundColor Red
    }
} else {
    Write-Host "`nNo Java installation found in common locations" -ForegroundColor Red
    Write-Host "Please run the full installation script again or install Java manually" -ForegroundColor Yellow
}

Write-Host "`nJava check completed!" -ForegroundColor Green

