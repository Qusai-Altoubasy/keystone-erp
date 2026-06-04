package com.keystone.erp.dto.finanacial;

import lombok.AllArgsConstructor;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Data
@AllArgsConstructor
public class FinancialResponseDTO {
    private BigDecimal currentBalance;
    private List<FinancialRecordsDTO> recordsList;

    @Data
    @AllArgsConstructor
    public static class   FinancialRecordsDTO{
        private long id;
        private String description;
        private BigDecimal amount;
        private LocalDateTime date;
    }
}
