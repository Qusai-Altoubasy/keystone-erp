package com.keystone.erp.controllers;

import com.keystone.erp.dto.Ai.AiAnalyticsResponseDTO;
import com.keystone.erp.dto.Ai.AiQueryRequestDTO;
import com.keystone.erp.dto.analytics.MainAnalyticsDTO;
import com.keystone.erp.services.analytics.AnalyticsService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/analytics")
@CrossOrigin(origins = "*")
@RequiredArgsConstructor

public class AnalyticsController {

//    private final AiAnalyticsService aiService;
    final private AnalyticsService analyticsService;

//    @PostMapping("/query")
//    public ResponseEntity<AiAnalyticsResponseDTO> query(@RequestBody AiQueryRequestDTO request) {
//        return ResponseEntity.ok(aiService.interpretQuestion(request));
//    }

    @GetMapping("/main")
    public ResponseEntity<MainAnalyticsDTO> mainAnalytics() {
        return ResponseEntity.ok(analyticsService.getMainAnalytics());
    }
}
