package com.keystone.erp.services.sales;

import com.keystone.erp.dto.analytics.SalesDashboardProjection;
import com.keystone.erp.dto.sales.*;
import com.keystone.erp.entities.sales.Sale;
import com.keystone.erp.entities.sales.SaleItem;
import com.keystone.erp.entities.sales.SaleStatus;
import com.keystone.erp.exceptions.NegativeInvoiceException;
import com.keystone.erp.repositories.sales.SaleItemRepository;
import com.keystone.erp.repositories.sales.SaleRepository;
import com.keystone.erp.services.customer.PaymentService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
public class SaleService {

    private final SaleRepository saleRepository;
    private final PaymentService paymentService;
    private final SaleItemRepository saleItemRepository;
    private final SaleCreationService saleCreationService;
    private final SaleDeletionService saleDeletionService;

    @Transactional
    public SaleSummaryDTO processSale(SaleRequest request) {
        return saleCreationService.createSale(request);
    }

    @Transactional
    public void deleteItem(Long itemId){
        saleDeletionService.deleteSaleItem(itemId);
    }

    @Transactional
    public void deleteSale(Long saleId) {
        saleDeletionService.deleteSale(saleId);
    }

    public List<SaleSummaryDTO> getSalesSummaryWithAllItemsInStatus(SaleStatus status) {

        return saleRepository.findAllSalesWithAllItemsInStatus(status)
                .stream()
                .map(sale -> new SaleSummaryDTO(
                        sale.getId(),
                        sale.getDate(),
                        sale.getCustomer() != null ? sale.getCustomer().getName() : sale.getCustomerPhone(),
                        sale.getTotalAmount(),
                        sale.isGomla(),
                        sale.isFacebook()
                ))
                .toList();
    }

    public List<SaleSummaryDTO> getSalesSummaryByDateAndAllItemsStatus(SaleStatus status, LocalDateTime startDate, LocalDateTime endDate) {
        if (endDate == null) {
            endDate = LocalDateTime.now();
        }
        if (startDate == null) {
            startDate = endDate.minusDays(7);
        }

        return saleRepository.findAllSalesByDateAndAllItemsStatus(startDate, endDate, status).stream()
                .map(sale -> new SaleSummaryDTO(
                        sale.getId(),
                        sale.getDate(),
                        sale.getCustomer() != null ? sale.getCustomer().getName() : sale.getCustomerPhone(),
                        sale.getTotalAmount(),
                        sale.isGomla(),
                        sale.isFacebook()
                ))
                .toList();
    }

    public SaleResponseDTO getSaleResponseById(Long id) {
        Sale sale = saleRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("الفاتورة غير موجودة"));

        return mapToResponseDTO(sale);
    }

    private SaleResponseDTO mapToResponseDTO(Sale sale) {
        SaleResponseDTO dto = new SaleResponseDTO();
        dto.setId(sale.getId());
        dto.setDate(sale.getDate());
        dto.setCustomerName(sale.getCustomer() != null ? sale.getCustomer().getName() : sale.getCustomerPhone());
        dto.setCustomerPhone(sale.getCustomerPhone());
        dto.setGomla(sale.isGomla());
        dto.setFacebook(sale.isFacebook());
        dto.setTotalAmount(sale.getTotalAmount());
        dto.setRemainingAmount(sale.getRemainingAmount());
        dto.setDeposit(sale.getDeposit());
        dto.setDiscount(sale.getTotalDiscount());
        dto.setDeliveryFee(sale.getDeliveryFee());
        dto.setDesignFee(sale.getDesignFee());
        dto.setDeliveryTarget(sale.getDeliveryTarget());

        List<SaleResponseDTO.ItemResponseDTO> itemDTOs = sale.getItems().stream().map(item -> {
            SaleResponseDTO.ItemResponseDTO itemDto = new SaleResponseDTO.ItemResponseDTO();
            itemDto.setId(item.getId());
            itemDto.setProductName(item.getProduct().getName());
            itemDto.setGroomName(item.getGroomName());
            itemDto.setQuantity(item.getQuantity());
            itemDto.setPrice(item.getPrice());
            itemDto.setStatus(item.getStatus().name());
            return itemDto;
        }).toList();

        dto.setItems(itemDTOs);
        return dto;
    }

    @Transactional
    public SaleStatusDTO updateItemStatus(Long itemId, SaleStatus newStatus) {
        SaleItem item = saleItemRepository.findById(itemId)
                .orElseThrow(() -> new RuntimeException("الصنف غير موجود"));

        item.setStatus(newStatus);
        saleItemRepository.save(item);
        String customerName;
        String phone;
        String groomName;
        Sale sale = item.getSale();

        if (sale.getCustomer() != null) {
            customerName = sale.getCustomer().getName();
            phone = sale.getCustomer().getPhoneNumber();
        }
        else  {
            customerName = null;
            phone= sale.getCustomerPhone();
        }

        groomName = item.getGroomName();

        return new SaleStatusDTO(
                sale.getId(),
                item.getId(),
                sale.getDate(),
                customerName,
                groomName,
                phone,
                sale.getDeliveryTarget(),
                item.getStatus(),
                item.getProduct().getName(),
                item.getQuantity(),
                sale.getRemainingAmount()
        );
    }

    @Transactional
    public SaleSummaryDTO updateAllItemsStatusInSale(Long saleId, SaleStatus newStatus) {
        Sale sale = saleRepository.findById(saleId)
                .orElseThrow(() -> new RuntimeException("الفاتورة غير موجودة"));

        sale.getItems().forEach(item -> item.setStatus(newStatus));
        String customerName;
        if(sale.getCustomer()!=null){
            customerName = sale.getCustomer().getName();
        }else {
            customerName = sale.getCustomerPhone();
        }

        saleRepository.save(sale);
        return new SaleSummaryDTO(
                sale.getId(),
                sale.getDate(),
                customerName,
                sale.getTotalAmount(),
                sale.isGomla(),
                sale.isFacebook()
        );
    }

    public List<SaleStatusDTO> getItemsByStatus(SaleStatus status) {
        return saleItemRepository.findByStatusOrderBySaleDateDesc(status).stream()
                .map(item -> {
                    String customerName;
                    String phone;
                    String groomName;
                    Sale sale = item.getSale();

                    if (sale.getCustomer() != null) {
                        customerName = sale.getCustomer().getName();
                        phone = sale.getCustomer().getPhoneNumber();
                    }
                    else  {
                        customerName = sale.getCustomerPhone();
                        phone= sale.getCustomerPhone();
                    }

                    groomName = item.getGroomName();

                    return new SaleStatusDTO(
                            sale.getId(),
                            item.getId(),
                            sale.getDate(),
                            customerName,
                            groomName,
                            phone,
                            sale.getDeliveryTarget(),
                            item.getStatus(),
                            item.getProduct().getName(),
                            item.getQuantity(),
                            sale.getRemainingAmount()
                    );
                })
                .toList();
    }

    public List<SaleItemSummaryDTO> getSalesItem(Long productId){
        return saleItemRepository.findByProductIdOrderBySaleDateDesc(productId).stream()
                .map(saleItem ->
                     new SaleItemSummaryDTO(
                            saleItem.getSale().getDate(),
                            saleItem.getProduct().getName(),
                            saleItem.getQuantity()
                    )
        ).toList();
    }

    @Transactional
    public SaleSummaryDTO payAmount(Long saleId, BigDecimal amount) {
        log.info("Processing payment for Sale ID: {}. Amount: {}", saleId, amount);

        Sale sale = saleRepository.findById(saleId)
                .orElseThrow(() -> new RuntimeException("الفاتورة غير موجودة"));

        String customerName;

        if (sale.getCustomer() != null) {
            paymentService.processPayment(sale.getCustomer().getId(), amount);
            customerName = sale.getCustomer().getName();
        } else if (amount.compareTo(sale.getRemainingAmount()) > 0){
            throw new NegativeInvoiceException
                    ("مبلغ الدفعة لا يمكن ان يكون اكبر من الباقي من قيمة الفاتورة. الباقي من قيمة الفاتورة = " + sale.getRemainingAmount());
        } else {
            BigDecimal newRemaining = sale.getRemainingAmount().subtract(amount);
            sale.setRemainingAmount(newRemaining);

            sale.setDeposit(sale.getDeposit().add(amount));

            saleRepository.save(sale);

            log.info("Payment Successful! Sale ID: {}, New Remaining: {}",
                    sale.getId(), sale.getRemainingAmount());

            customerName = sale.getCustomerPhone();
        }


        saleRepository.save(sale);
        return new SaleSummaryDTO(
                sale.getId(),
                sale.getDate(),
                customerName,
                sale.getTotalAmount(),
                sale.isGomla(),
                sale.isFacebook()
        );
    }

    // Helper Method for analytics
    public SalesDashboardProjection comprehensiveSalesStats(){
        return saleRepository.getComprehensiveSalesStats();
    }
}