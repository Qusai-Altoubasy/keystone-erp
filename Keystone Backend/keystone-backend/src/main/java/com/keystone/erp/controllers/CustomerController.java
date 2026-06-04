package com.keystone.erp.controllers;

import com.keystone.erp.dto.customer.CustomerLookupDTO;
import com.keystone.erp.dto.customer.CustomerStatementDTO;
import com.keystone.erp.entities.customer.Customer;
import com.keystone.erp.services.customer.CustomerService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/customers")
@CrossOrigin(origins = "*")
@RequiredArgsConstructor
public class CustomerController {

    private final CustomerService customerService;

    @GetMapping("/lookup")
    public List<CustomerLookupDTO> getLookup() {
        return customerService.getCustomersLookup();
    }

    @GetMapping
    public List<Customer> getAll() {
        return customerService.getAllCustomers();
    }

    @PostMapping
    public ResponseEntity<Customer> addCustomer(@Valid @RequestBody Customer customer) {
        return new ResponseEntity<>(customerService.saveCustomer(customer), HttpStatus.CREATED);
    }

    @GetMapping("/{id}")
    public ResponseEntity<Customer> getById(@PathVariable Long id) {
        return ResponseEntity.ok(customerService.getCustomerById(id));
    }

    @GetMapping("/{id}/transactions")
    public ResponseEntity<CustomerStatementDTO> getTransactions(@PathVariable Long id) {
        return ResponseEntity.ok(customerService.getCustomerStatement(id));
    }

    @GetMapping("/{id}/fullDetailsTransactions")
    public ResponseEntity<CustomerStatementDTO> getFullDetailsTransactions(@PathVariable Long id) {
        return ResponseEntity.ok(customerService.getCustomerFullDetailsStatement(id));
    }

    @GetMapping("/area")
    public List<Customer> getByArea(@RequestParam String area) {
        return customerService.getCustomersByArea(area);
    }

}