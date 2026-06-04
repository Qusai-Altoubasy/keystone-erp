    package com.keystone.erp.controllers;

    import com.keystone.erp.dto.sales.*;
    import com.keystone.erp.entities.sales.SaleStatus;
    import com.keystone.erp.services.sales.SaleService;
    import lombok.RequiredArgsConstructor;
    import org.springframework.format.annotation.DateTimeFormat;
    import org.springframework.http.HttpStatus;
    import org.springframework.http.ResponseEntity;
    import org.springframework.web.bind.annotation.*;

    import java.math.BigDecimal;
    import java.time.LocalDateTime;
    import java.util.List;
    import java.util.Map;

    @RestController
    @RequestMapping("/api/sales")
    @CrossOrigin(origins = "*")
    @RequiredArgsConstructor
    public class SaleController {

        private final SaleService saleService;

        @PostMapping("/create")
        public ResponseEntity<SaleSummaryDTO> createSale(@RequestBody SaleRequest request) {
            return new ResponseEntity<>(saleService.processSale(request), HttpStatus.CREATED);
        }

        @GetMapping("/getSalesSummaryWithDeliveredStatus")
        public ResponseEntity<List<SaleSummaryDTO>> getSalesSummaryDeliveredStatus(
        ) {
            return ResponseEntity.ok(saleService.getSalesSummaryWithAllItemsInStatus(SaleStatus.DELIVERED));
        }

        @GetMapping("/getSalesSummaryWithVerifiedStatus")
        public ResponseEntity<List<SaleSummaryDTO>> getSalesSummaryVerifiedStatus(
                @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime start,
                @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime end
        ) {
            return ResponseEntity.ok(saleService.getSalesSummaryByDateAndAllItemsStatus(SaleStatus.VERIFIED, start, end));
        }

        @GetMapping("/{id}")
        public ResponseEntity<SaleResponseDTO> getSaleById(@PathVariable Long id) {
            return ResponseEntity.ok(saleService.getSaleResponseById(id));
        }

        @DeleteMapping("/{id}")
        public ResponseEntity<Map<String, String>> deleteSale(@PathVariable Long id) {
            saleService.deleteSale(id);
            return ResponseEntity.ok(Map.of("message", "تم حذف الفاتورة وإرجاع الكميات بنجاح"));
        }

        @DeleteMapping("/items/{id}")
        public ResponseEntity<Map<String, String>> deleteSaleItem(@PathVariable Long id) {
            saleService.deleteItem(id);
            return ResponseEntity.ok(Map.of("message", "تم حذف المنتج وإرجاع الكميات بنجاح"));
        }

        @PatchMapping("/{id}/status")
        public ResponseEntity<SaleSummaryDTO> updateAllItemsStatus(
                @PathVariable Long id,
                @RequestParam SaleStatus status) {
            return ResponseEntity.ok(saleService.updateAllItemsStatusInSale(id, status));
        }

        @PatchMapping("/items/{itemId}/status")
        public ResponseEntity<SaleStatusDTO> updateSingleItemStatus(
                @PathVariable Long itemId,
                @RequestParam SaleStatus status) {
            return ResponseEntity.ok(saleService.updateItemStatus(itemId, status));
        }

        @GetMapping("/items/by-status/{status}")
        public ResponseEntity<List<SaleStatusDTO>> getItemsByStatus(@PathVariable SaleStatus status) {
            return ResponseEntity.ok(saleService.getItemsByStatus(status));
        }

        @GetMapping("/sales-item/{productId}")
        public ResponseEntity<List<SaleItemSummaryDTO>> getSalesItem(@PathVariable long productId) {
            return ResponseEntity.ok(saleService.getSalesItem(productId));
        }

        @PatchMapping("/{id}/pay")
        public ResponseEntity<SaleSummaryDTO> payAmount(
                @PathVariable Long id,
                @RequestParam BigDecimal amount) {
            return ResponseEntity.ok(saleService.payAmount(id, amount));
        }


    }