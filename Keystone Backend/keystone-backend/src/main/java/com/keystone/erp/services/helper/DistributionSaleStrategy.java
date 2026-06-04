package com.keystone.erp.services.helper;

import com.keystone.erp.entities.sales.Sale;
import com.keystone.erp.repositories.sales.SaleRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;

@Service
@RequiredArgsConstructor
public class DistributionSaleStrategy {

    private final SaleRepository saleRepository;

    @Transactional
    public void distributeFifo(long customerId, BigDecimal amount) {

        List<Sale> sales = saleRepository
                .findByCustomerIdAndRemainingAmountGreaterThanOrderByDateAsc(customerId, BigDecimal.ZERO);

        BigDecimal remainingAmount = amount;
        for (Sale sale : sales) {
            if (remainingAmount.compareTo(BigDecimal.ZERO) <= 0) break;

            if (remainingAmount.compareTo(sale.getRemainingAmount()) >= 0) {
                remainingAmount = remainingAmount.subtract(sale.getRemainingAmount());
                sale.setRemainingAmount(BigDecimal.ZERO);
                sale.setDeposit(sale.getTotalAmount());
            } else {
                sale.setRemainingAmount(sale.getRemainingAmount().subtract(remainingAmount));
                sale.setDeposit(sale.getDeposit().add(remainingAmount));
                remainingAmount = BigDecimal.ZERO;
            }
        }
        saleRepository.saveAll(sales);
    }

    public void distributeLifo(long customerId, BigDecimal amount) {

        List<Sale> sales = saleRepository
                .findByCustomerIdAndDepositGreaterThanOrderByDateDesc(customerId, BigDecimal.ZERO);

        BigDecimal remainingToReverse = amount;
        for (Sale sale : sales) {
            if (remainingToReverse.compareTo(BigDecimal.ZERO) <= 0) break;

            BigDecimal currentDeposit = sale.getDeposit();
            if (remainingToReverse.compareTo(currentDeposit) >= 0) {
                sale.setRemainingAmount(sale.getRemainingAmount().add(currentDeposit));
                sale.setDeposit(BigDecimal.ZERO);
                remainingToReverse = remainingToReverse.subtract(currentDeposit);
            } else {
                sale.setRemainingAmount(sale.getRemainingAmount().add(remainingToReverse));
                sale.setDeposit(sale.getDeposit().subtract(remainingToReverse));
                remainingToReverse = BigDecimal.ZERO;
            }
        }
        saleRepository.saveAll(sales);
    }
}
