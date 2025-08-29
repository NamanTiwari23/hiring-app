package com.example;

import com.example.service.WebhookService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class WebhookSqlSolverApplication implements CommandLineRunner {
    
    private static final Logger logger = LoggerFactory.getLogger(WebhookSqlSolverApplication.class);
    
    @Autowired
    private WebhookService webhookService;
    
    public static void main(String[] args) {
        SpringApplication.run(WebhookSqlSolverApplication.class, args);
    }
    
    @Override
    public void run(String... args) throws Exception {
        logger.info("Application started. Processing webhook flow...");
        
        try {
            // Add a small delay to ensure all beans are properly initialized
            Thread.sleep(2000);
            
            webhookService.processWebhookFlow();
            
            logger.info("Webhook flow completed successfully!");
            
            // Keep the application running for a while to see the logs
            Thread.sleep(5000);
            
        } catch (Exception e) {
            logger.error("Error during webhook flow execution: ", e);
            throw e;
        }
    }
} 