package com.keystone.erp.entities.sales;

import com.keystone.erp.entities.product.Product;
import jakarta.persistence.*;
import lombok.Data;
import com.fasterxml.jackson.annotation.JsonIgnore;

import java.math.BigDecimal;

@Data
@Entity
@Table(name = "sale_items")
public class SaleItem {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "sale_id")
    @JsonIgnore
    private Sale sale;

    @ManyToOne
    @JoinColumn(name = "product_id")
    private Product product;

    private int quantity;
    @Column(precision = 10, scale = 3)
    private BigDecimal price;
    @Column(precision = 10, scale = 3)
    private BigDecimal purchasePrice;

    private String groomName;

    @Enumerated(EnumType.STRING)
    private SaleStatus status;

}