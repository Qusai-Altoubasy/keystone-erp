package com.keystone.erp.services.financial;

import com.keystone.erp.dto.finanacial.FinancialResponseDTO;
import com.keystone.erp.entities.financial.Financial;
import com.keystone.erp.entities.financial.FinancialRecords;
import com.keystone.erp.entities.sales.SaleItem;
import com.keystone.erp.repositories.Financial.FinancialRecordsRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
public class FinancialService {
    private final FinancialRecordsRepository financialRecordsRepository;
    private final TreasuryService treasuryService;

    @Transactional
    public void createSaleRecord(SaleItem saleItem){
        log.info("Creating financial record for sale item: {}", saleItem.getId());

        Financial treasury = treasuryService.addToTreasury(saleItem.getPurchasePrice());

        String description = saleItem.getProduct().getName() + " : " + saleItem.getQuantity();

        FinancialRecords record = new FinancialRecords();

        record.setAmount(saleItem.getPurchasePrice());
        record.setDateTime(LocalDateTime.now());
        record.setCurrentBalanceAfterAction(treasury.getCurrentBalance());
        record.setSaleItem(saleItem);
        record.setDescription(description);

        FinancialRecords saved = financialRecordsRepository.save(record);
        log.info("Financial record created: ID={}, Amount={}", saved.getId(), saved.getAmount());
    }

    @Transactional
    public void createPaymentRecord(BigDecimal amount){
        log.info("Creating payment record: Amount={}", amount);

        Financial treasury = treasuryService.subtractFromTreasury(amount);

        FinancialRecords financialRecords = new FinancialRecords();

        financialRecords.setDescription("دفعة");
        financialRecords.setAmount(amount);
        financialRecords.setDateTime(LocalDateTime.now());
        financialRecords.setCurrentBalanceAfterAction(treasury.getCurrentBalance());
        financialRecords.setSaleItem(null);
        FinancialRecords saved = financialRecordsRepository.save(financialRecords);

        log.info("Payed balance done successfully. ID: {}, Amount: {}", saved.getId(), amount);
    }

    @Transactional
    public void reverseSaleRecord(Long saleItemId) {
        log.warn("Reversing financial record for sale item: {}", saleItemId);

        FinancialRecords record = financialRecordsRepository.findBySaleItemId(saleItemId)
                .orElseThrow(() -> new RuntimeException("العنصر غير موجود"));

        treasuryService.subtractFromTreasury(record.getAmount());

        financialRecordsRepository.delete(record);

        log.info("Financial record reversed: ID={}, Amount={}", record.getId(), record.getAmount());
    }

    @Transactional
    public void deletePaymentRecord(Long recordId) {
        log.warn("Deleting payment record: ID={}", recordId);

        FinancialRecords record = financialRecordsRepository.findById(recordId)
                .orElseThrow(() -> new RuntimeException("الدفعة غير موجودة"));

        if (record.getSaleItem() != null) {
            throw new RuntimeException("لا يمكن حذف سجل متعلق بعنصر");
        }

        treasuryService.addToTreasury(record.getAmount());

        financialRecordsRepository.delete(record);

        log.info("Payment record deleted: ID={}", recordId);
    }

    public FinancialResponseDTO getStatement(LocalDateTime start, LocalDateTime end){
        log.info("Generating financial statement: {} to {}", start, end);

        LocalDateTime effectiveStart = start != null ? start : LocalDate.now().minusDays(3).atStartOfDay();
        LocalDateTime effectiveEnd = end != null ? end : LocalDateTime.now();

        List<FinancialRecords> records = financialRecordsRepository
                .findByDateTimeBetweenOrderByDateTimeDesc(effectiveStart, effectiveEnd);

        BigDecimal currentBalance = treasuryService.getCurrentBalance();

        List<FinancialResponseDTO.FinancialRecordsDTO> list =
                records.stream().map(financialRecord ->
                new FinancialResponseDTO.FinancialRecordsDTO(
                        financialRecord.getId(),
                        financialRecord.getDescription(),
                        financialRecord.getAmount(),
                        financialRecord.getDateTime()
                )).toList();

        return new FinancialResponseDTO(
                currentBalance,
                list
        );
    }

    public long getSaleIdByRecordId(Long recordId) {
        FinancialRecords financialRecord =  financialRecordsRepository.findById(recordId)
                .orElseThrow(() -> new RuntimeException("لا يوجد معلومات عن هذه الفاتورة"));

        if (financialRecord.getSaleItem() == null) {
            throw new RuntimeException("لا يوجد معلومات عن هذه الفاتورة");
        }
        return financialRecord.getSaleItem().getSale().getId();
    }

}
