package com.keystone.erp.services.financial;

import com.keystone.erp.entities.financial.Financial;
import com.keystone.erp.exceptions.NegativeInvoiceException;
import com.keystone.erp.repositories.Financial.FinancialRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;

@Slf4j
@Service
@RequiredArgsConstructor
public class TreasuryService {
    private final FinancialRepository financialRepository;

    @Transactional(readOnly = true)
    public Financial getTreasury() {

        Long defaultTreasuryId = 1L;
        return financialRepository.findById(defaultTreasuryId)
                .orElseThrow(() -> new RuntimeException("الخزنة غير موجودة"));
    }

    public BigDecimal getCurrentBalance() {
        return getTreasury().getCurrentBalance();
    }

    private void validateAmount(BigDecimal amount) {
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            throw new NegativeInvoiceException("يجب ان تكون القيمة اكبر من صفر");
        }
    }

    @Transactional
    public Financial addToTreasury(BigDecimal amount) {
        validateAmount(amount);

        Financial treasury = getTreasury();
        BigDecimal newBalance = treasury.getCurrentBalance().add(amount);
        treasury.setCurrentBalance(newBalance);

        Financial saved = financialRepository.save(treasury);
        log.info("Treasury updated: +{} -> Balance: {}", amount, newBalance);

        return saved;
    }

    @Transactional
    public Financial subtractFromTreasury(BigDecimal amount) {
        validateAmount(amount);

        Financial treasury = getTreasury();
        BigDecimal newBalance = treasury.getCurrentBalance().subtract(amount);

        if (newBalance.compareTo(BigDecimal.ZERO) < 0) {
            throw new RuntimeException(
                    "Insufficient treasury balance. Current: " + treasury.getCurrentBalance()
            );
        }

        treasury.setCurrentBalance(newBalance);

        Financial saved = financialRepository.save(treasury);
        log.info("Treasury updated: -{} -> Balance: {}", amount, newBalance);

        return saved;
    }

}
