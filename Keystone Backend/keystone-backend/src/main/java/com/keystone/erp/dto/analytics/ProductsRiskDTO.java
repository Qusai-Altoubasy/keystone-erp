package com.keystone.erp.dto.analytics;

import java.math.BigDecimal;

public interface ProductsRiskDTO {
    Long getId();
    String getName();
    Integer getCurrentQuantity();
    BigDecimal getAvgDailySold();
    BigDecimal getDaysOfStockLeft();
    String getRiskLevel();
    BigDecimal getTotalSold1m();
    Integer getTotalDays();
}