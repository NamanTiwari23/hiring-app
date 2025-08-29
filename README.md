# Webhook SQL Solver - Spring Boot Application

## Project Overview

This Spring Boot application solves SQL problems via webhook integration. The application:

1. **On startup**, sends a POST request to generate a webhook
2. **Based on the response**, solves a SQL problem and stores the result
3. **Sends the solution** (a final SQL query) to the returned webhook URL using a JWT token

## Problem Statement

The application solves the following SQL problem:

**Find the highest salary that was credited to an employee, but only for transactions that were not made on the 1st day of any month. Along with the salary, extract the employee data like name (combine first name and last name into one column), age and department who received this salary.**

### Database Schema

The application uses three tables:

1. **DEPARTMENT**: Contains details about the department
   - DEPARTMENT_ID (Primary Key)
   - DEPARTMENT_NAME

2. **EMPLOYEE**: Contains employee details
   - EMP_ID (Primary Key)
   - FIRST_NAME
   - LAST_NAME
   - DOB (Date of Birth)
   - GENDER
   - DEPARTMENT (Foreign Key referencing DEPARTMENT_ID)

3. **PAYMENTS**: Contains salary payment records
   - PAYMENT_ID (Primary Key)
   - EMP_ID (Foreign Key referencing EMP_ID)
   - AMOUNT (Salary credited)
   - PAYMENT_TIME (Date and time of the transaction)

### Expected Output Format

The SQL query should return:
- **SALARY**: The highest salary that was credited not on the 1st day of the month
- **NAME**: Combined first name and last name (e.g., "John Doe")
- **AGE**: The age of the employee who received that salary
- **DEPARTMENT_NAME**: Name of the department

## Technical Requirements

- **Spring Boot 3.2.0**
- **Java 17**
- **H2 Database** (in-memory)
- **Spring Data JPA**
- **RestTemplate** for HTTP requests
- **JWT** for authorization

## API Endpoints

### 1. Webhook Generation
- **URL**: `https://bfhldevapigw.healthrx.co.in/hiring/generateWebhook/JAVA`
- **Method**: POST
- **Body**:
```json
{
  "name": "John Doe",
  "regNo": "REG12347",
  "email": "john@example.com"
}
```

### 2. Solution Submission
- **URL**: `https://bfhldevapigw.healthrx.co.in/hiring/testWebhook/JAVA`
- **Method**: POST
- **Headers**:
  - Authorization: Bearer {accessToken}
  - Content-Type: application/json
- **Body**:
```json
{
  "finalQuery": "YOUR_SQL_QUERY_HERE"
}
```

## Question Assignment Logic

The question is assigned based on the last two digits of the registration number:
- **Odd digits** → Question 1 (this application)
- **Even digits** → Question 2

For this application, we use `REG12347` (ends with 47, which is odd).

## Project Structure

```
src/main/java/com/example/
├── WebhookSqlSolverApplication.java    # Main application class
├── config/
│   └── AppConfig.java                  # Configuration beans
├── dto/
│   ├── WebhookRequest.java             # Webhook generation request
│   ├── WebhookResponse.java            # Webhook generation response
│   └── SolutionRequest.java            # Solution submission request
├── entity/
│   ├── Department.java                 # Department entity
│   ├── Employee.java                   # Employee entity
│   └── Payment.java                    # Payment entity
├── repository/
│   ├── DepartmentRepository.java       # Department repository
│   ├── EmployeeRepository.java         # Employee repository
│   └── PaymentRepository.java          # Payment repository
└── service/
    └── WebhookService.java             # Main business logic
```

## How to Run

### Prerequisites
- Java 17 or higher
- Maven 3.6 or higher

### Build and Run

1. **Clone the repository**:
```bash
git clone <repository-url>
cd webhook-sql-solver
```

2. **Build the project**:
```bash
mvn clean package
```

3. **Run the application**:
```bash
java -jar target/webhook-sql-solver-1.0.0.jar
```

### Alternative: Run with Maven
```bash
mvn spring-boot:run
```

## Application Flow

1. **Startup**: The application implements `CommandLineRunner` to automatically start the webhook flow
2. **Webhook Generation**: Sends POST request to generate webhook and receive access token
3. **Data Initialization**: Populates the H2 database with sample data
4. **SQL Problem Solving**: Executes the SQL query to find the highest salary not on the 1st day
5. **Solution Submission**: Sends the SQL query to the webhook URL with JWT authorization

## Generated SQL Query

The application generates the following SQL query:

```sql
SELECT 
    p.AMOUNT as SALARY, 
    CONCAT(e.FIRST_NAME, ' ', e.LAST_NAME) as NAME, 
    YEAR(CURRENT_DATE) - YEAR(e.DOB) as AGE, 
    d.DEPARTMENT_NAME 
FROM PAYMENTS p 
JOIN EMPLOYEE e ON p.EMP_ID = e.EMP_ID 
JOIN DEPARTMENT d ON e.DEPARTMENT = d.DEPARTMENT_ID 
WHERE DAY(p.PAYMENT_TIME) != 1 
AND p.AMOUNT = (SELECT MAX(AMOUNT) FROM PAYMENTS WHERE DAY(PAYMENT_TIME) != 1)
```

## Logging

The application provides detailed logging for:
- Webhook generation requests and responses
- Database initialization
- SQL query generation
- Solution submission requests and responses

## Configuration

The application uses the following configuration in `application.properties`:
- H2 in-memory database
- JPA with Hibernate
- Detailed SQL logging
- Debug-level logging for the application package

## Dependencies

- `spring-boot-starter-web`: Web application support
- `spring-boot-starter-webflux`: WebFlux support (alternative to RestTemplate)
- `spring-boot-starter-data-jpa`: JPA and Hibernate support
- `h2`: In-memory database
- `jjwt`: JWT token handling
- `spring-boot-starter-test`: Testing support

## Notes

- The application uses an in-memory H2 database that gets recreated on each startup
- No controllers/endpoints are exposed - the flow runs automatically on startup
- The application includes proper error handling and logging
- JWT token is used in the Authorization header for the solution submission 