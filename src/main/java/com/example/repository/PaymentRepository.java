package com.example.repository;

import com.example.entity.Payment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.List;

@Repository
public interface PaymentRepository extends JpaRepository<Payment, Long> {
    
    @Query("SELECT p FROM Payment p WHERE DAY(p.paymentTime) != 1 ORDER BY p.amount DESC")
    List<Payment> findPaymentsNotOnFirstDayOrderByAmountDesc();
    
    @Query("SELECT MAX(p.amount) FROM Payment p WHERE DAY(p.paymentTime) != 1")
    BigDecimal findMaxAmountNotOnFirstDay();
} 