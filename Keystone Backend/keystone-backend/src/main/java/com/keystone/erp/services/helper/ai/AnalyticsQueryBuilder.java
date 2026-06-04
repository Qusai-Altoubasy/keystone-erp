package com.keystone.erp.services.helper.ai;

import com.keystone.erp.dto.Ai.AiAnalyticsContractDTO;
import org.springframework.stereotype.Service;

import java.util.LinkedHashSet;
import java.util.Set;

@Service
public class AnalyticsQueryBuilder {

    public String build(AiAnalyticsContractDTO dto) {

        Set<String> selectFields = new LinkedHashSet<>();
        selectFields.addAll(dto.getDimensions());
        selectFields.addAll(dto.getMeasures());

        String selectClause = String.join(", ", selectFields);

        return String.format("""
            SELECT %s
            FROM %s
            ORDER BY %s %s
            LIMIT %d
        """,
                selectClause,
                dto.getSourceTable(),
                dto.getOrderBy().getField(),
                dto.getOrderBy().getDirection().toUpperCase(),
                dto.getLimit()
        );
    }
}
