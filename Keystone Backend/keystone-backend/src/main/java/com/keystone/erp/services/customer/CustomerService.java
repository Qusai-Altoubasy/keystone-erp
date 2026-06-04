package com.keystone.erp.services.customer;

import com.keystone.erp.dto.customer.CustomerLookupDTO;
import com.keystone.erp.dto.customer.CustomerStatementDTO;
import com.keystone.erp.entities.customer.Customer;
import com.keystone.erp.entities.customer.Payment;
import com.keystone.erp.entities.sales.Sale;
import com.keystone.erp.exceptions.CustomerNotFoundException;
import com.keystone.erp.repositories.customer.CustomerRepository;
import com.keystone.erp.repositories.customer.PaymentRepository;
import com.keystone.erp.repositories.sales.SaleRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class CustomerService {

    private final CustomerRepository customerRepository;
    private final SaleRepository saleRepository;
    private final PaymentRepository paymentRepository;

    public List<CustomerLookupDTO> getCustomersLookup() {
        log.info("Fetching lightweight customer lookup list");
        return customerRepository.findAll()
                .stream()
                .map(c -> new CustomerLookupDTO(c.getId(), c.getName()))
                .toList();
    }

    public Customer saveCustomer(Customer customer) {
        log.info("Adding new customer to the system: {}", customer.getName());
        return customerRepository.save(customer);
    }

    public List<Customer> getAllCustomers() {
        return customerRepository.findAll();
    }

    public Customer getCustomerById(Long id) {
        return customerRepository.findById(id)
                .orElseThrow(() -> new CustomerNotFoundException(id.toString()));
    }

    public void updateBalance(Customer customer, BigDecimal newBalance) {
        customer.setCurrentBalance(newBalance);
        customerRepository.save(customer);
    }

    private List<CustomerStatementDTO.TransactionDTO> paymentsToTransactionDtoMapper(List<Payment> payments) {
        return payments.stream().map(payment -> new CustomerStatementDTO.TransactionDTO(
                payment.getPaymentDate(),
                "PAYMENT",
                payment.getAmount(),
                payment.getId(),
                "دفعة",
                null
        )).toList();
    }

    private List<CustomerStatementDTO.TransactionDTO> salesToTransactionDtoMapper (List<Sale> sales) {
        return sales.stream().map(sale -> {

            List<String> itemDetails = sale.getItems().stream().map(item -> {
                StringBuilder sb = new StringBuilder();
                sb.append(item.getProduct().getName());
                sb.append(", عدد: ").append(item.getQuantity());

                if (item.getGroomName() != null && !item.getGroomName().trim().isEmpty()) {
                    sb.append(item.getGroomName());
                }
                sb.append(", السعر: ").append(item.getPrice());

                return sb.toString();
            }).collect(Collectors.toList());

            if (sale.getDesignFee().compareTo(BigDecimal.ZERO) > 0)
                itemDetails.add("أجور تصميم: " + sale.getDesignFee());
            if (sale.getDeliveryFee().compareTo(BigDecimal.ZERO) > 0)
                itemDetails.add("أجور توصيل: " + sale.getDeliveryFee());
            if (sale.getTotalDiscount().compareTo(BigDecimal.ZERO) > 0)
                itemDetails.add("خصم: " + sale.getTotalDiscount());

            return(new CustomerStatementDTO.TransactionDTO(
                    sale.getDate(),
                    "SALE",
                    sale.getRemainingAmount(),
                    sale.getId(),
                    "مشتريات",
                    itemDetails
            ));
        }).toList();

    }

    public CustomerStatementDTO getCustomerStatement(Long customerId) {
        log.info("Generating financial statement for customer ID: {}", customerId);
        Customer customer = getCustomerById(customerId);

        List<Sale> sales = saleRepository
                .findByCustomerIdAndRemainingAmountGreaterThanOrderByDateDesc(customerId, BigDecimal.ZERO);

        if (sales.isEmpty()) {
            return new CustomerStatementDTO(
                    customer.getName(),
                    customer.getCurrentBalance(),
                    List.of()
            );
        }

        LocalDateTime date = sales.getLast().getDate();

        List<Payment> payments = paymentRepository
                .findByCustomerIdAndPaymentDateAfterOrderByPaymentDateDesc(customerId, date);

        List<CustomerStatementDTO.TransactionDTO> transactions = new ArrayList<>();
        transactions.addAll(salesToTransactionDtoMapper(sales));
        transactions.addAll(paymentsToTransactionDtoMapper(payments));

        transactions.sort(Comparator.comparing(CustomerStatementDTO.TransactionDTO::getDate).reversed());

        return new CustomerStatementDTO(
                customer.getName(),
                customer.getCurrentBalance(),
                transactions
        );
    }

    public CustomerStatementDTO getCustomerFullDetailsStatement(Long customerId) {
        log.info("Generating Full Details financial statement for customer ID: {}", customerId);

        Customer customer = getCustomerById(customerId);

        List<Sale> sales = saleRepository.findByCustomerIdOrderByDateDesc(customerId);
        List<Payment> payments = paymentRepository.findByCustomerIdOrderByPaymentDateDesc(customerId);

        List<CustomerStatementDTO.TransactionDTO> transactions = new ArrayList<>();
        transactions.addAll(salesToTransactionDtoMapper(sales));
        transactions.addAll(paymentsToTransactionDtoMapper(payments));

        transactions.sort(Comparator.comparing(CustomerStatementDTO.TransactionDTO::getDate).reversed());

        return new CustomerStatementDTO(
                customer.getName(),
                customer.getCurrentBalance(),
                transactions
        );
    }

    public List<Customer> getCustomersByArea(String area) {
        return customerRepository.findByAddressContaining(area);
    }
}