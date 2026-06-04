package com.keystone.erp.dto.Ai;

import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.Data;
import java.util.List;

@Data
public class AiAnalyticsContractDTO {

    private String metric;
    private String period;

    private List<String> dimensions;
    private List<String> measures;

    private Integer limit;

    @JsonProperty("order_by")
    private OrderBy orderBy;

    @JsonProperty("source_table")
    private String sourceTable;

    @Data
    public static class OrderBy {
        private String field;
        private String direction; // asc | desc
    }
}
