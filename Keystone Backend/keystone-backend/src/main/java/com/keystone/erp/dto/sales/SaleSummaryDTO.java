package com.keystone.erp.dto.sales;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class SaleSummaryDTO {
    private Long id;
    private LocalDateTime date;
    private String customerName;
    private BigDecimal totalAmount;
    private boolean Gomla;
    private boolean facebook;
}