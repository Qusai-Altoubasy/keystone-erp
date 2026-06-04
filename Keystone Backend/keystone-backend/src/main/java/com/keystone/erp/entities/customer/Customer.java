package com.keystone.erp.entities.customer;

import com.keystone.erp.entities.sales.Sale;
import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import jakarta.persistence.Id;

import java.math.BigDecimal;
import java.util.List;

@Entity
@Table(name = "customer")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Customer {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true)
    private String name;

    private String phoneNumber;
    private String address;

    @NotNull(message = "رصيد الزبون لا يمكن ان يكون فارغاً")
    @Min(value = 0, message = "لا يمكن ان يكون رصيد الزبون اقل من صفر")
    @Column(precision = 10, scale = 3, nullable = false)
    private BigDecimal currentBalance;


    @OneToMany(mappedBy = "customer")
    @JsonIgnore
    private List<Sale> sales;

    @OneToMany(mappedBy = "customer", cascade = CascadeType.ALL)
    @JsonIgnore
    private List<Payment> payments;

}