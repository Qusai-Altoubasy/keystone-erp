package com.keystone.erp.entities.financial;

import com.keystone.erp.entities.sales.SaleItem;
import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "financial_records")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class FinancialRecords {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(precision = 10, scale = 3)
    private BigDecimal amount;
    @Column(precision = 19, scale = 4)
    private BigDecimal currentBalanceAfterAction;

    private String description;

    private LocalDateTime dateTime;

    @OneToOne
    @JoinColumn(name = "item_id")
    @JsonIgnore
    private SaleItem saleItem;
}
