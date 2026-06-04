package com.keystone.erp.dto.analytics;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class MainAnalyticsDTO {
    private BigDecimal totalSalesAmount;
    private BigDecimal totalSalesProfit;
    private int salesCount;

    private List<ProductsRiskDTO> products;

    private List<BigDecimal> last30DaysSales;
}
