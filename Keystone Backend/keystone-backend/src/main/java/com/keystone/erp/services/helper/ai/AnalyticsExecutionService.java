package com.keystone.erp.services.helper.ai;

import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class AnalyticsExecutionService {

    private final JdbcTemplate jdbcTemplate;

    public List<Map<String, Object>> executeQuery(String builtQuery) {
        return jdbcTemplate.queryForList(builtQuery);
    }
}
