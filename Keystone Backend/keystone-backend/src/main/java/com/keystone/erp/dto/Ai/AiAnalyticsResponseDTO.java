package com.keystone.erp.dto.Ai;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class AiAnalyticsResponseDTO {

    private String metric;
    private List<Map<String, Object>> results;
    private LocalDateTime timestamp;
}
