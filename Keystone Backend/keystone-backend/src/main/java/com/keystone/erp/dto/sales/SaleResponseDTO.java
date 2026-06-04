package com.keystone.erp.dto.sales;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Data
public class SaleResponseDTO {
    private Long id;
    private LocalDateTime date;
    private String customerName;
    private String customerPhone;
    private String deliveryTarget;
    private boolean gomla;
    private boolean facebook;
    private BigDecimal totalAmount;
    private BigDecimal remainingAmount;
    private BigDecimal deposit;
    private BigDecimal discount;
    private BigDecimal deliveryFee;
    private BigDecimal designFee;
    private List<ItemResponseDTO> items;

    @Data
    public static class ItemResponseDTO {
        private Long id;
        private String productName;
        private String groomName;
        private int quantity;
        private BigDecimal price;
        private String status;
    }
}