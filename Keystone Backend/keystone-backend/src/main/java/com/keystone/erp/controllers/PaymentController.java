package com.keystone.erp.controllers;

import com.keystone.erp.entities.customer.Customer;
import com.keystone.erp.services.customer.PaymentService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;

@RestController
@RequestMapping("/api/payment")
@CrossOrigin(origins = "*")
@RequiredArgsConstructor
public class PaymentController {
    private final PaymentService paymentService;

    @PostMapping("/{customerId}/pay")
    public ResponseEntity<Customer> payAmount(@PathVariable Long customerId, @RequestParam BigDecimal amount) {
        return ResponseEntity.ok(paymentService.processPayment(customerId, amount));
    }

    @DeleteMapping("/deletePayment/{paymentId}")
    public ResponseEntity<Customer> deletePayment(@PathVariable Long paymentId) {
        return ResponseEntity.ok(paymentService.reversePayment(paymentId));
    }

}
