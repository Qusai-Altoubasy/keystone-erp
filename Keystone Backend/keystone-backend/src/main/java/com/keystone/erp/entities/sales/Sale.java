package com.keystone.erp.entities.sales;

import com.keystone.erp.entities.customer.Customer;
import jakarta.persistence.*;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Data
@Entity
@Table(name = "sales")
public class Sale {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private LocalDateTime date;
    private String customerPhone;
    private String deliveryTarget;

    @ManyToOne
    @JoinColumn(name = "customer_id")
    private Customer customer;

    private boolean isGomla;
    private boolean facebook;
    private boolean quran;
    private boolean delivery;

    @Column(precision = 10, scale = 3)
    private BigDecimal totalAmount;
    @Column(precision = 10, scale = 3)
    private BigDecimal totalDiscount;
    @Column(precision = 10, scale = 3)
    private BigDecimal deposit;
    @Column(precision = 10, scale = 3)
    private BigDecimal remainingAmount;
    @Column(precision = 10, scale = 3)
    private BigDecimal purchasePrice;

    @Column(precision = 3)
    private BigDecimal deliveryFee;
    @Column(precision = 3)
    private BigDecimal designFee;

    @OneToMany(mappedBy = "sale", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<SaleItem> items;
}