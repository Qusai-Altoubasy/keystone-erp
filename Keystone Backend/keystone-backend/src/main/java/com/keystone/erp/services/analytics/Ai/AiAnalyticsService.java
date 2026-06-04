//package com.keystone.erp.services.analytics.Ai;
//
//import com.keystone.erp.dto.Ai.AiAnalyticsContractDTO;
//import com.keystone.erp.dto.Ai.AiAnalyticsResponseDTO;
//import com.keystone.erp.dto.Ai.AiQueryRequestDTO;
//import com.keystone.erp.services.helper.ai.AiAnalyticsValidationService;
//import com.keystone.erp.services.helper.ai.AnalyticsExecutionService;
//import com.keystone.erp.services.helper.ai.AnalyticsQueryBuilder;
//import lombok.RequiredArgsConstructor;
//import lombok.extern.slf4j.Slf4j;
//import org.springframework.beans.factory.annotation.Value;
//import org.springframework.http.HttpEntity;
//import org.springframework.http.HttpHeaders;
//import org.springframework.http.MediaType;
//import org.springframework.http.ResponseEntity;
//import org.springframework.stereotype.Service;
//import org.springframework.web.client.RestTemplate;
//import tools.jackson.databind.ObjectMapper;
//
//import java.time.LocalDateTime;
//import java.util.List;
//import java.util.Map;
//
//@Slf4j
//@Service
//@RequiredArgsConstructor
//public class AiAnalyticsService {
//
//    @Value("${FASTAPI_URL}")
//    private String fastApiUrl;
//    private final RestTemplate restTemplate;
//
//    private final AiAnalyticsValidationService aiAnalyticsValidationService;
//    private final AnalyticsQueryBuilder analyticsQueryBuilder;
//    private final ObjectMapper objectMapper ;
//    private final AnalyticsExecutionService executionService;
//
//
//    public AiAnalyticsResponseDTO interpretQuestion(AiQueryRequestDTO request) {
//        request.setSentAt(LocalDateTime.now());
//        log.info("Sending question to FastAPI at {}: {}", request.getSentAt(), request.getQuestion());
//
//        HttpHeaders headers = new HttpHeaders();
//        headers.setContentType(MediaType.APPLICATION_JSON);
//
//        HttpEntity<AiQueryRequestDTO> entity = new HttpEntity<>(request, headers);
//
//
//        ResponseEntity<String> response = restTemplate.postForEntity(fastApiUrl, entity, String.class);
//        log.info("Received response at {}: {}", LocalDateTime.now(), response.getBody());
//        String aiResponse =  response.getBody();
//        AiAnalyticsContractDTO contract = objectMapper.readValue(aiResponse, AiAnalyticsContractDTO.class);
//        aiAnalyticsValidationService.validate(contract);
//        String query = analyticsQueryBuilder.build(contract);
//        List<Map<String,Object>> results = executionService.executeQuery(query);
//        log.info("Query executed successfully. Rows returned: {}", results.size());
//        return new AiAnalyticsResponseDTO(
//                contract.getMetric(),
//                results,
//                java.time.LocalDateTime.now()
//        );
//    }
//}
