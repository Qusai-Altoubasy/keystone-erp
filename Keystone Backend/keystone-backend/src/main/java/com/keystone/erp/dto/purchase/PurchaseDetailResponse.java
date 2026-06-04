package com.keystone.erp.dto.purchase;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public record PurchaseDetailResponse(
        Long purchaseId,
        LocalDateTime date,
        BigDecimal totalCost,
        List<ItemDetail> items
) {
    public PurchaseDetailResponse(Long purchaseId, LocalDateTime date, BigDecimal totalCost) {
        this(purchaseId, date, totalCost, List.of());
    }

    public record ItemDetail(
            long itemId,
            String productName,
            Integer quantity,
            BigDecimal cost
    ) {}
}