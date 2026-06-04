package com.keystone.erp.services.helper.ai;

import com.keystone.erp.dto.Ai.AiAnalyticsContractDTO;
import org.springframework.stereotype.Service;

import java.util.Map;
import java.util.Set;

@Service
public class AiAnalyticsValidationService {

    private static final Set<String> ALLOWED_TABLES = Set.of(
            "analytics_customer_6m",
            "analytics_product_6m",
            "analytics_inventory_risk_6m"
    );

    private static final Map<String, Set<String>> TABLE_COLUMNS = Map.of(
            "analytics_customer_6m", Set.of(
                    "customer_id", "profit", "orders"
            ),
            "analytics_product_6m", Set.of(
                    "product_id", "orders", "qty", "profit_margin"
            ),
            "analytics_inventory_risk_6m", Set.of(
                    "id", "days_of_stock_left"
            )
    );

    public void validate(AiAnalyticsContractDTO dto) {

        if (!ALLOWED_TABLES.contains(dto.getSourceTable())) {
            throw new IllegalArgumentException("Invalid source table");
        }

        Set<String> allowedColumns =
                TABLE_COLUMNS.get(dto.getSourceTable());

        for (String dim : dto.getDimensions()) {
            if (!allowedColumns.contains(dim)) {
                throw new IllegalArgumentException("Invalid dimension: " + dim);
            }
        }

        for (String measure : dto.getMeasures()) {
            if (!allowedColumns.contains(measure)) {
                throw new IllegalArgumentException("Invalid measure: " + measure);
            }
        }

        if (!allowedColumns.contains(dto.getOrderBy().getField())) {
            throw new IllegalArgumentException("Invalid order_by field");
        }

        String dir = dto.getOrderBy().getDirection().toLowerCase();
        if (!dir.equals("asc") && !dir.equals("desc")) {
            throw new IllegalArgumentException("Invalid order direction");
        }

        if (dto.getLimit() == null || dto.getLimit() <= 0 || dto.getLimit() > 50) {
            throw new IllegalArgumentException("Invalid limit");
        }
    }
}
