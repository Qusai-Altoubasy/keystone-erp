package com.keystone.erp.dto.sales;

import com.keystone.erp.entities.sales.SaleStatus;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public record SaleStatusDTO(
        Long saleId,
        Long saleItemId,
        LocalDateTime date,
        String customerName,
        String groomName,
        String customerPhone,
        String deliveryTarget,
        SaleStatus status,
        String productName,
        int qty,
        BigDecimal price
) {}