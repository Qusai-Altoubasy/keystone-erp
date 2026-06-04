package com.keystone.erp.repositories.sales;

import com.keystone.erp.dto.analytics.SalesDashboardProjection;
import com.keystone.erp.entities.sales.Sale;
import com.keystone.erp.entities.sales.SaleStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface SaleRepository extends JpaRepository<Sale, Long> {

    List<Sale> findByDateBetweenOrderByDateDesc(LocalDateTime start, LocalDateTime end);

    @Query("SELECT s FROM Sale s WHERE s.items IS NOT EMPTY AND NOT EXISTS " +
            "(SELECT si FROM SaleItem si WHERE si.sale = s AND si.status != :status)" +
            " ORDER BY s.date DESC")
    List<Sale> findAllSalesWithAllItemsInStatus(@Param("status") SaleStatus status);

    @Query("SELECT s FROM Sale s WHERE s.date BETWEEN :startDate AND :endDate " +
            "AND s.items IS NOT EMPTY " +
            "AND NOT EXISTS (SELECT si FROM SaleItem si WHERE si.sale = s AND si.status != :status) " +
            "ORDER BY s.date DESC")
    List<Sale> findAllSalesByDateAndAllItemsStatus(
            @Param("startDate") LocalDateTime startDate,
            @Param("endDate") LocalDateTime endDate,
            @Param("status") SaleStatus status
    );

    List<Sale> findByCustomerIdAndRemainingAmountGreaterThanOrderByDateDesc(long customerId, BigDecimal amount);

    List<Sale> findByCustomerIdOrderByDateDesc(long customerId);

    List<Sale> findByCustomerIdAndRemainingAmountGreaterThanOrderByDateAsc(long customerId, BigDecimal amount);

    List<Sale> findByCustomerIdAndDepositGreaterThanOrderByDateDesc(long customerId, BigDecimal amount);

    @Query(value = """
        WITH daily_stats AS (
            SELECT 
                DATE(date) as sale_date,
                SUM(total_amount) as daily_sum,
                SUM(delivery_fee) as daily_delivery,
                SUM(purchase_price) as daily_purchase,
                COUNT(*) as daily_count
            FROM sales
            WHERE date >= CURRENT_DATE - INTERVAL '29 days'
            GROUP BY DATE(date)
        )
        SELECT 
            COALESCE(SUM(daily_sum) FILTER (WHERE sale_date = CURRENT_DATE), 0) as todaySales,
            COALESCE(SUM(daily_sum - daily_delivery - daily_purchase) FILTER (WHERE sale_date = CURRENT_DATE), 0) as todayProfit,
            COALESCE(SUM(daily_count) FILTER (WHERE sale_date = CURRENT_DATE), 0) as todayCount,
            (SELECT ARRAY_AGG(daily_sum ORDER BY sale_date ASC) FROM daily_stats) as last30DaysSeries
        FROM daily_stats
        """, nativeQuery = true)
    SalesDashboardProjection getComprehensiveSalesStats();
}