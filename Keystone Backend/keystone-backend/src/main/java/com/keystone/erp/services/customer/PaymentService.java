package com.keystone.erp.services.customer;

import com.keystone.erp.entities.customer.Customer;
import com.keystone.erp.entities.customer.Payment;
import com.keystone.erp.repositories.customer.PaymentRepository;
import com.keystone.erp.services.helper.DistributionSaleStrategy;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Slf4j
@Service
@RequiredArgsConstructor
public class PaymentService {
    private final PaymentRepository paymentRepository;
    private final CustomerService customerService;
    private final DistributionSaleStrategy distributionSaleStrategy;

    private void validatePaymentAmount(Customer customer, BigDecimal amount) {
        BigDecimal newBalance = customer.getCurrentBalance().subtract(amount);

        if (newBalance.compareTo(BigDecimal.ZERO) < 0) {
            throw new RuntimeException("لا يمكن لرصيد الزبون ان يكون بالسالب");
        }
    }

    @Transactional
    private Payment createPaymentRecord(Customer customer, BigDecimal amount) {
        Payment payment = new Payment();

        payment.setAmount(amount);
        payment.setPaymentDate(LocalDateTime.now());
        payment.setCustomer(customer);

        return paymentRepository.save(payment);
    }

    @Transactional
    public Customer processPayment(long customerId, BigDecimal amount) {
        log.info("Processing payment for customer ID: {}, Amount: {}",
                customerId, amount);

        Customer customer = customerService.getCustomerById(customerId);
        validatePaymentAmount(customer,amount);

        Payment payment = createPaymentRecord(customer,amount);

        BigDecimal newBalance = customer.getCurrentBalance().subtract(amount);
        customerService.updateBalance(customer, newBalance);

        distributionSaleStrategy.distributeFifo(customerId, amount);

        log.info("Payment processed successfully: ID={}, Amount={}",
                payment.getId(), amount);
        return customer;
    }

    @Transactional
    public Customer reversePayment(Long paymentId) {
        log.warn("Reversing payment: ID={}", paymentId);

        Payment payment = paymentRepository.findById(paymentId)
                .orElseThrow(()-> new RuntimeException("الدفعة غير موجودة"));

        Customer customer = payment.getCustomer();

        BigDecimal newBalance = customer.getCurrentBalance().add(payment.getAmount());
        customerService.updateBalance(customer, newBalance);

        distributionSaleStrategy.distributeLifo(customer.getId(), payment.getAmount());

        paymentRepository.delete(payment);

        log.info("Payment ID: {} has been deleted.", paymentId);

        return customer;
    }

}