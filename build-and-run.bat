@echo off
echo ========================================
echo   Building and Running Spring Boot App
echo ========================================
echo.

echo Checking if Java is installed...
java -version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Java is not installed or not in PATH
    echo Please run install-prerequisites.bat first
    pause
    exit /b 1
)

echo Checking if Maven is installed...
mvn -version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Maven is not installed or not in PATH
    echo Please run install-prerequisites.bat first
    pause
    exit /b 1
)

echo Java and Maven are available!
echo.

echo Building the application...
mvn clean package -DskipTests

if %errorlevel% neq 0 (
    echo ERROR: Build failed!
    pause
    exit /b 1
)

echo.
echo Build successful! JAR file created at: target/webhook-sql-solver-1.0.0.jar
echo.

echo Running the application...
echo The application will:
echo 1. Generate a webhook
echo 2. Initialize database with sample data
echo 3. Solve the SQL problem
echo 4. Submit the solution
echo.
echo Press Ctrl+C to stop the application
echo.

java -jar target/webhook-sql-solver-1.0.0.jar

pause
