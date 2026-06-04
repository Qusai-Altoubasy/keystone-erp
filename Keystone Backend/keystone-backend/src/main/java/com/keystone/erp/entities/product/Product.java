package com.keystone.erp.entities.product;

import jakarta.persistence.*;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import lombok.*;

import java.math.BigDecimal;

@Entity
@Table(name = "products")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Product {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true)
    @NotBlank(message = "اسم المنتج لا يمكن أن يكون فارغاً")
    private String name;

    @Min(value = 0, message = "السعر لا يمكن أن يكون أقل من صفر")
    @Column(precision = 10, scale = 3)
    private BigDecimal price;

    @Min(value = 0, message = "سعر الشراء لا يمكن أن تكون أقل من صفر")
    @Column(precision = 10, scale = 3)
    private BigDecimal purchasePrice;

    @Min(value = 0, message = "الكمية لا يمكن أن تكون أقل من صفر")
    private int quantity;
}