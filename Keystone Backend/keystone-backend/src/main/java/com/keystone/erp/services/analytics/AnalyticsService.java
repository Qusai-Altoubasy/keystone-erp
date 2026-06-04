package com.keystone.erp.services.analytics;

import com.keystone.erp.dto.analytics.MainAnalyticsDTO;
import com.keystone.erp.dto.analytics.SalesDashboardProjection;
import com.keystone.erp.services.products.ProductService;
import com.keystone.erp.services.sales.SaleService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
public class AnalyticsService {
    private final SaleService saleService;
    private final ProductService productService;

    public MainAnalyticsDTO getMainAnalytics(){
        SalesDashboardProjection stats = saleService.comprehensiveSalesStats();

        MainAnalyticsDTO mainAnalyticsDTO = new MainAnalyticsDTO();

        mainAnalyticsDTO.setTotalSalesAmount(stats.getTodaySales() != null ? stats.getTodaySales() : BigDecimal.ZERO);
        mainAnalyticsDTO.setTotalSalesProfit(stats.getTodayProfit() != null ? stats.getTodayProfit() : BigDecimal.ZERO);
        mainAnalyticsDTO.setSalesCount(stats.getTodayCount() != null ? stats.getTodayCount().intValue() : 0);

        mainAnalyticsDTO.setProducts(productService.getRisk1m());

        mainAnalyticsDTO.setLast30DaysSales(stats.getLast30DaysSeries() != null ? stats.getLast30DaysSeries() : List.of());

        return mainAnalyticsDTO;
    }
}
