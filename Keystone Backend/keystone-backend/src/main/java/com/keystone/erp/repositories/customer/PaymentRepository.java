package com.keystone.erp.repositories.customer;

import com.keystone.erp.entities.customer.Payment;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDateTime;
import java.util.List;

public interface PaymentRepository extends JpaRepository<Payment, Long> {

    List<Payment> findByCustomerIdAndPaymentDateAfterOrderByPaymentDateDesc(long customerId, LocalDateTime date);

    List<Payment> findByCustomerIdOrderByPaymentDateDesc(long customerId);
}
