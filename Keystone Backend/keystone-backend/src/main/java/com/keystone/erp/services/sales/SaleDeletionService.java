package com.keystone.erp.services.sales;

import com.keystone.erp.entities.customer.Customer;
import com.keystone.erp.entities.product.Product;
import com.keystone.erp.entities.sales.Sale;
import com.keystone.erp.entities.sales.SaleItem;
import com.keystone.erp.exceptions.NegativeInvoiceException;
import com.keystone.erp.repositories.sales.SaleItemRepository;
import com.keystone.erp.repositories.sales.SaleRepository;
import com.keystone.erp.services.customer.CustomerService;
import com.keystone.erp.services.financial.FinancialService;
import com.keystone.erp.services.products.ProductService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;

@Slf4j
@Service
@RequiredArgsConstructor
public class SaleDeletionService {
    private final SaleRepository saleRepository;
    private final SaleItemRepository saleItemRepository;
    private final ProductService productService;
    private final CustomerService customerService;
    private final FinancialService financialService;

    private void reverseCustomerBalance(Sale sale,  BigDecimal balance) {
        if (sale.getCustomer() == null) {
            return;
        }
        Customer customer = sale.getCustomer();

        BigDecimal newBalance = customer.getCurrentBalance().subtract(balance);
        if (newBalance.compareTo(BigDecimal.ZERO) < 0) {
            throw new NegativeInvoiceException(
                    String.format("لا يمكن حذف الفاتورة او العنصر. رصيد الزبون سيصبح سالباً: %.2f", newBalance)
            );
        }

        customerService.updateBalance(customer, newBalance);
        log.debug("Customer balance reversed: {}", newBalance);
    }

    private void restoreProductStock(SaleItem item) {
        Product product = item.getProduct();
        int newQuantity = product.getQuantity() + item.getQuantity();

        if (newQuantity < product.getQuantity()) {
            throw new NegativeInvoiceException("لا يمكن لكمية المنتج ان تصبح سالبة");
        }

        log.debug("Restoring stock: Product={}, +{} -> {}",
                product.getName(), item.getQuantity(), newQuantity);

        productService.updateProductDetails(
                product.getId(),
                null,
                newQuantity,
                null
        );
    }

    private void deleteFinancialRecords(SaleItem item) {
        financialService.reverseSaleRecord(item.getId());
    }

    private void updateSaleTotalsAfterItemDeletion(Sale sale, BigDecimal itemPrice) {
        if (sale.getCustomer() == null && sale.getRemainingAmount().compareTo(itemPrice) < 0) {
            throw new NegativeInvoiceException("لا يمكن لقيمة الفاتورة ان تصبح بالسالب.");
        }

        BigDecimal newTotal = sale.getTotalAmount().subtract(itemPrice);
        BigDecimal newRemaining = sale.getRemainingAmount().subtract(itemPrice);

        sale.setTotalAmount(newTotal);
        sale.setRemainingAmount(newRemaining);

        saleRepository.save(sale);
    }

    @Transactional
    public void deleteSale(Long saleId) {
        log.warn("Deleting sale: ID={}", saleId);

        Sale sale = saleRepository.findById(saleId)
                .orElseThrow(() -> new RuntimeException("الفاتورة غير موجودة"));

        reverseCustomerBalance(sale, sale.getTotalAmount());

        for (SaleItem item : sale.getItems()) {
            restoreProductStock(item);
            deleteFinancialRecords(item);
        }

        saleRepository.delete(sale);

        log.info("Sale deleted: ID={}", saleId);
    }

    @Transactional
    public void deleteSaleItem(Long itemId) {
        log.warn("Deleting sale item: ID={}", itemId);

        SaleItem item = saleItemRepository.findById(itemId)
                .orElseThrow(() -> new RuntimeException("العنصر غير موجود."));

        Sale sale = item.getSale();
        if (sale.getItems().size() == 1) {
            deleteSale(sale.getId());
            return;
        }

        reverseCustomerBalance(sale, item.getPrice());

        restoreProductStock(item);

        deleteFinancialRecords(item);

        updateSaleTotalsAfterItemDeletion(sale, item.getPrice());

        sale.getItems().remove(item);
        saleItemRepository.delete(item);

        log.info("Sale item deleted: ID={}", itemId);
    }
}