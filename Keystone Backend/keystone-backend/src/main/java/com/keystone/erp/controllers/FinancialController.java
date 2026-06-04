package com.keystone.erp.controllers;

import com.keystone.erp.dto.finanacial.FinancialResponseDTO;
import com.keystone.erp.services.financial.FinancialService;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Map;

@RestController
@RequestMapping("/api/financial")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class FinancialController {

    private final FinancialService financialService;

    @GetMapping
    public ResponseEntity<FinancialResponseDTO> getFinancial(
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime start,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime end){

        return ResponseEntity.ok(financialService.getStatement(start, end));
    }

    @PostMapping("/createPaymentRecord")
    public ResponseEntity<Void> payAmount(@RequestParam BigDecimal amount){
        financialService.createPaymentRecord(amount);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/details/{id}")
    public ResponseEntity<Map<String, Long>> getFinancialDetails(@PathVariable Long id){
        return ResponseEntity.ok(Map.of("saleId", financialService.getSaleIdByRecordId(id)));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Map<String, String>> deleteFinancialRecord(@PathVariable Long id){
        financialService.deletePaymentRecord(id);
        return ResponseEntity.ok(Map.of("message", "تم حذف المبلغ وتعديل الخزنة بنجاح"));
    }
}