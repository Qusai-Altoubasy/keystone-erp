package com.keystone.erp.dto.analytics;

import java.math.BigDecimal;
import java.util.List;

public interface SalesDashboardProjection {
    BigDecimal getTodaySales();
    BigDecimal getTodayProfit();
    Long getTodayCount();
    List<BigDecimal> getLast30DaysSeries();
}