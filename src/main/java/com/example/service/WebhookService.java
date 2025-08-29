package com.example.service;

import com.example.dto.SolutionRequest;
import com.example.dto.WebhookRequest;
import com.example.dto.WebhookResponse;
import com.example.entity.Department;
import com.example.entity.Employee;
import com.example.entity.Payment;
import com.example.repository.DepartmentRepository;
import com.example.repository.EmployeeRepository;
import com.example.repository.PaymentRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Service
public class WebhookService {
    
    private static final Logger logger = LoggerFactory.getLogger(WebhookService.class);
    
    private static final String WEBHOOK_GENERATION_URL = "https://bfhldevapigw.healthrx.co.in/hiring/generateWebhook/JAVA";
    private static final String WEBHOOK_SUBMISSION_URL = "https://bfhldevapigw.healthrx.co.in/hiring/testWebhook/JAVA";
    
    @Autowired
    private RestTemplate restTemplate;
    
    @Autowired
    private DepartmentRepository departmentRepository;
    
    @Autowired
    private EmployeeRepository employeeRepository;
    
    @Autowired
    private PaymentRepository paymentRepository;
    
    public void processWebhookFlow() {
        try {
            logger.info("Starting webhook flow...");
            
            // Step 1: Generate webhook
            logger.info("Step 1: Generating webhook...");
            WebhookResponse webhookResponse = generateWebhook();
            logger.info("Webhook generated successfully: {}", webhookResponse.getWebhook());
            logger.info("Access token received: {}", webhookResponse.getAccessToken() != null ? "Present" : "Missing");
            
            // Step 2: Initialize data
            logger.info("Step 2: Initializing database with sample data...");
            initializeData();
            
            // Step 3: Solve SQL problem
            logger.info("Step 3: Solving SQL problem...");
            String sqlQuery = solveSqlProblem();
            logger.info("SQL Query generated: {}", sqlQuery);
            
            // Step 4: Submit solution
            logger.info("Step 4: Submitting solution...");
            submitSolution(webhookResponse.getAccessToken(), sqlQuery);
            logger.info("Solution submitted successfully!");
            
        } catch (Exception e) {
            logger.error("Error in webhook flow: ", e);
            throw new RuntimeException("Failed to process webhook flow", e);
        }
    }
    
    private WebhookResponse generateWebhook() {
        // Using REG12347 - last two digits are 47 (odd), so this will get Question 1
        WebhookRequest request = new WebhookRequest("John Doe", "REG12347", "john@example.com");
        
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);
        
        HttpEntity<WebhookRequest> entity = new HttpEntity<>(request, headers);
        
        logger.info("Sending webhook generation request to: {}", WEBHOOK_GENERATION_URL);
        logger.info("Request body: {}", request);
        
        ResponseEntity<WebhookResponse> response = restTemplate.postForEntity(
                WEBHOOK_GENERATION_URL, entity, WebhookResponse.class);
        
        if (response.getBody() == null) {
            throw new RuntimeException("No response body received from webhook generation");
        }
        
        return response.getBody();
    }
    
    private void initializeData() {
        logger.info("Initializing database with sample data...");
        
        // Create departments
        Department hr = departmentRepository.save(new Department("HR"));
        Department finance = departmentRepository.save(new Department("Finance"));
        Department engineering = departmentRepository.save(new Department("Engineering"));
        Department sales = departmentRepository.save(new Department("Sales"));
        Department marketing = departmentRepository.save(new Department("Marketing"));
        Department it = departmentRepository.save(new Department("IT"));
        
        // Create employees
        Employee emp1 = employeeRepository.save(new Employee("John", "Williams", LocalDate.of(1980, 5, 15), "Male", engineering));
        Employee emp2 = employeeRepository.save(new Employee("Sarah", "Johnson", LocalDate.of(1990, 7, 20), "Female", finance));
        Employee emp3 = employeeRepository.save(new Employee("Michael", "Smith", LocalDate.of(1985, 2, 10), "Male", engineering));
        Employee emp4 = employeeRepository.save(new Employee("Emily", "Brown", LocalDate.of(1992, 11, 30), "Female", sales));
        Employee emp5 = employeeRepository.save(new Employee("David", "Jones", LocalDate.of(1988, 9, 5), "Male", marketing));
        Employee emp6 = employeeRepository.save(new Employee("Olivia", "Davis", LocalDate.of(1995, 4, 12), "Female", hr));
        Employee emp7 = employeeRepository.save(new Employee("James", "Wilson", LocalDate.of(1983, 3, 25), "Male", it));
        Employee emp8 = employeeRepository.save(new Employee("Sophia", "Anderson", LocalDate.of(1991, 8, 17), "Female", sales));
        Employee emp9 = employeeRepository.save(new Employee("Liam", "Miller", LocalDate.of(1979, 12, 1), "Male", hr));
        Employee emp10 = employeeRepository.save(new Employee("Emma", "Taylor", LocalDate.of(1993, 6, 28), "Female", marketing));
        
        // Create payments
        paymentRepository.save(new Payment(emp2, new BigDecimal("65784.00"), LocalDateTime.of(2025, 1, 1, 13, 44, 12)));
        paymentRepository.save(new Payment(emp4, new BigDecimal("62736.00"), LocalDateTime.of(2025, 1, 6, 18, 36, 37)));
        paymentRepository.save(new Payment(emp1, new BigDecimal("69437.00"), LocalDateTime.of(2025, 1, 1, 10, 19, 21)));
        paymentRepository.save(new Payment(emp3, new BigDecimal("67183.00"), LocalDateTime.of(2025, 1, 2, 17, 21, 57)));
        paymentRepository.save(new Payment(emp2, new BigDecimal("66273.00"), LocalDateTime.of(2025, 2, 1, 11, 49, 15)));
        paymentRepository.save(new Payment(emp5, new BigDecimal("71475.00"), LocalDateTime.of(2025, 1, 1, 7, 24, 14)));
        paymentRepository.save(new Payment(emp1, new BigDecimal("70837.00"), LocalDateTime.of(2025, 2, 3, 19, 11, 31)));
        paymentRepository.save(new Payment(emp6, new BigDecimal("69628.00"), LocalDateTime.of(2025, 1, 2, 10, 41, 15)));
        paymentRepository.save(new Payment(emp4, new BigDecimal("71876.00"), LocalDateTime.of(2025, 2, 1, 12, 16, 47)));
        paymentRepository.save(new Payment(emp3, new BigDecimal("70098.00"), LocalDateTime.of(2025, 2, 3, 10, 11, 17)));
        paymentRepository.save(new Payment(emp6, new BigDecimal("67827.00"), LocalDateTime.of(2025, 2, 2, 19, 21, 27)));
        paymentRepository.save(new Payment(emp5, new BigDecimal("69871.00"), LocalDateTime.of(2025, 2, 5, 17, 54, 17)));
        paymentRepository.save(new Payment(emp2, new BigDecimal("72984.00"), LocalDateTime.of(2025, 3, 5, 9, 37, 35)));
        paymentRepository.save(new Payment(emp1, new BigDecimal("67982.00"), LocalDateTime.of(2025, 3, 1, 6, 9, 51)));
        paymentRepository.save(new Payment(emp6, new BigDecimal("70198.00"), LocalDateTime.of(2025, 3, 2, 10, 34, 35)));
        paymentRepository.save(new Payment(emp4, new BigDecimal("74998.00"), LocalDateTime.of(2025, 3, 2, 9, 27, 26)));
        
        logger.info("Database initialized successfully!");
    }
    
    private String solveSqlProblem() {
        // Find the highest salary that was credited not on the 1st day of any month
        BigDecimal maxSalary = paymentRepository.findMaxAmountNotOnFirstDay();
        
        if (maxSalary == null) {
            throw new RuntimeException("No payments found that are not on the 1st day of the month");
        }
        
        // Find the payment with the highest salary (not on 1st day)
        List<Payment> payments = paymentRepository.findPaymentsNotOnFirstDayOrderByAmountDesc();
        Payment highestPayment = payments.get(0);
        
        Employee employee = highestPayment.getEmployee();
        Department department = employee.getDepartment();
        
        // Build the SQL query - corrected to match the exact problem requirements
        String sqlQuery = 
            "SELECT " +
            "p.AMOUNT as SALARY, " +
            "CONCAT(e.FIRST_NAME, ' ', e.LAST_NAME) as NAME, " +
            "YEAR(CURRENT_DATE) - YEAR(e.DOB) as AGE, " +
            "d.DEPARTMENT_NAME " +
            "FROM PAYMENTS p " +
            "JOIN EMPLOYEE e ON p.EMP_ID = e.EMP_ID " +
            "JOIN DEPARTMENT d ON e.DEPARTMENT = d.DEPARTMENT_ID " +
            "WHERE DAY(p.PAYMENT_TIME) != 1 " +
            "AND p.AMOUNT = (SELECT MAX(AMOUNT) FROM PAYMENTS WHERE DAY(PAYMENT_TIME) != 1)";
        
        logger.info("Highest salary not on 1st day: {}", maxSalary);
        logger.info("Employee: {} {}, Age: {}, Department: {}", 
                   employee.getFirstName(), employee.getLastName(), 
                   employee.getAge(), department.getDepartmentName());
        
        return sqlQuery;
    }
    
    private void submitSolution(String accessToken, String sqlQuery) {
        SolutionRequest request = new SolutionRequest(sqlQuery);
        
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);
        headers.setBearerAuth(accessToken);
        
        HttpEntity<SolutionRequest> entity = new HttpEntity<>(request, headers);
        
        logger.info("Sending solution submission request to: {}", WEBHOOK_SUBMISSION_URL);
        logger.info("Request body: {}", request);
        logger.info("Using access token: {}", accessToken != null ? "Present" : "Missing");
        
        ResponseEntity<String> response = restTemplate.postForEntity(
                WEBHOOK_SUBMISSION_URL, entity, String.class);
        
        logger.info("Solution submission response status: {}", response.getStatusCode());
        logger.info("Solution submission response: {}", response.getBody());
    }
} 