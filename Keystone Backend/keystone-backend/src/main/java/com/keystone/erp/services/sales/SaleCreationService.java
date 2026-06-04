package com.keystone.erp.services.sales;

import com.keystone.erp.dto.sales.SaleRequest;
import com.keystone.erp.dto.sales.SaleSummaryDTO;
import com.keystone.erp.entities.customer.Customer;
import com.keystone.erp.entities.product.Product;
import com.keystone.erp.entities.sales.Sale;
import com.keystone.erp.entities.sales.SaleItem;
import com.keystone.erp.entities.sales.SaleStatus;
import com.keystone.erp.exceptions.NegativeInvoiceException;
import com.keystone.erp.repositories.sales.SaleRepository;
import com.keystone.erp.services.customer.CustomerService;
import com.keystone.erp.services.customer.PaymentService;
import com.keystone.erp.services.financial.FinancialService;
import com.keystone.erp.services.helper.PriceCalculator;
import com.keystone.erp.services.products.ProductService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class SaleCreationService {
    private final PriceCalculator priceCalculator;
    private final ProductService productService;
    private final CustomerService  customerService;
    private final SaleRepository saleRepository;
    private final PaymentService  paymentService;
    private final FinancialService financialService;

    private static final BigDecimal QTY_DIVISOR = new BigDecimal("100");
    private static final BigDecimal DESIGN_FEE_PER_ITEM = new BigDecimal("1.000");
    private static final BigDecimal DELIVERY_FEE = new BigDecimal("3.000");
    private static final int SCALE = 4;

    private BigDecimal calculateManualPrice(BigDecimal manualPrice, int quantity) {
        BigDecimal quantityRatio = BigDecimal.valueOf(quantity)
                .divide(QTY_DIVISOR, SCALE, RoundingMode.HALF_UP);

        return manualPrice.multiply(quantityRatio)
                .setScale(3, RoundingMode.HALF_UP);
    }

    private BigDecimal calculateItemPrice(Product product, int quantity,
                                         boolean isGomla, boolean hasGroomName, BigDecimal manualPrice) {

        if (manualPrice != null && manualPrice.compareTo(BigDecimal.ZERO) > 0) {
            return calculateManualPrice(manualPrice, quantity);
        }

        return priceCalculator.calculatePrice(product, quantity, isGomla, hasGroomName);
    }

    private BigDecimal calculateItemPurchaseCost(Product product, int quantity) {
        BigDecimal quantityRatio = BigDecimal.valueOf(quantity)
                .divide(QTY_DIVISOR, SCALE, RoundingMode.HALF_UP);

        return product.getPurchasePrice()
                .multiply(quantityRatio)
                .setScale(3, RoundingMode.HALF_UP);
    }

    private BigDecimal calculateTotalDesignFees(List<SaleRequest.ItemRequest> items, boolean isGomla) {
        if (isGomla) {
            long designCount = items.stream()
                    .filter(item -> hasGroomName(item.getGroomName()))
                    .filter(item -> !item.isDesignReady())
                    .count();
            return DESIGN_FEE_PER_ITEM.multiply(BigDecimal.valueOf(designCount));
        }
        return BigDecimal.ZERO;
    }

    private boolean hasGroomName(String groomName) {
        return groomName != null && !groomName.trim().isEmpty();
    }

    private void reduceProductStock(Product product, int quantity) {
        if (product.getQuantity() < quantity) {
            throw new IllegalArgumentException("الكمية المطلوبة غير متوفرة من المنتج : " + product.getName());
        }

        int newQuantity = product.getQuantity() - quantity;

        log.debug("Reducing stock: Product={}, {} -> {}",
                product.getName(), product.getQuantity(), newQuantity);

        productService.updateProductDetails(
                product.getId(),
                null,
                newQuantity,
                null
        );
    }

    private SaleStatus determineItemStatus(SaleRequest.ItemRequest item) {
        String groomName = item.getGroomName();
        if (groomName == null || groomName.trim().isEmpty()) {
            return SaleStatus.READY;
        }

        return item.isDesignReady()
                ? SaleStatus.PRINTING
                : SaleStatus.DESIGN;

    }

    private void validateSaleRequest(SaleRequest request) {
        if (request == null) {
            throw new IllegalArgumentException("بيانات الفاتورة مطلوبة");
        }

        if (request.getItems() == null || request.getItems().isEmpty()) {
            throw new IllegalArgumentException("يجب إضافة منتج واحد على الأقل");
        }

        if (request.getDiscount() < 0) {
            throw new NegativeInvoiceException("الخصم لا يمكن أن يكون سالباً");
        }

        if (request.getDeposit() == null || request.getDeposit().compareTo(BigDecimal.ZERO) < 0) {
            throw new NegativeInvoiceException("العربون لا يمكن أن يكون سالباً");
        }
    }

    private Sale buildSaleEntity(SaleRequest request) {
        Sale sale = new Sale();

        sale.setDate(LocalDateTime.now());
        sale.setCustomerPhone(request.getCustomerPhone());
        sale.setDeliveryTarget(request.getDeliveryTarget());
        sale.setGomla(request.isGomla());
        sale.setDelivery(request.isDelivery());
        sale.setTotalDiscount(BigDecimal.valueOf(request.getDiscount()));
        sale.setFacebook(request.isFacebook());
        sale.setQuran(request.getItems() != null &&
                request.getItems().getFirst().getManualPrice().compareTo(BigDecimal.ZERO) > 0);

        return sale;
    }

    private List<SaleItem> processItems(SaleRequest request, Sale sale) {
        List<SaleItem>  items = new ArrayList<>();
        request.getItems().forEach(item -> {

            Product product = productService.getById(item.getProductId());
            reduceProductStock(product, item.getQuantity());

            boolean hasGroomName = hasGroomName(item.getGroomName());
            BigDecimal itemPrice = calculateItemPrice
                    (product, item.getQuantity(), sale.isGomla(), hasGroomName, item.getManualPrice());

            BigDecimal itemCost =  calculateItemPurchaseCost(product, item.getQuantity());

            SaleItem saleItem = new SaleItem();
            saleItem.setProduct(product);
            saleItem.setSale(sale);
            saleItem.setQuantity(item.getQuantity());
            saleItem.setPrice(itemPrice);
            saleItem.setPurchasePrice(itemCost);
            saleItem.setGroomName(hasGroomName ? item.getGroomName() : null);

            SaleStatus saleStatus = determineItemStatus(item);
            saleItem.setStatus(saleStatus);

            items.add(saleItem);
        });
        return items;
    }

    @Transactional
    public SaleSummaryDTO createSale(SaleRequest request) {
        log.info("Creating new sale");

        validateSaleRequest(request);

        Sale sale = buildSaleEntity(request);

        List<SaleItem> saleItems;
        saleItems = processItems(request, sale);

        BigDecimal totalInvoiceAmount = BigDecimal.ZERO;
        BigDecimal totalDesignFees;
        BigDecimal totalCost = BigDecimal.ZERO;

        for (SaleItem saleItem : saleItems) {
            totalCost = totalCost.add(saleItem.getPurchasePrice());
            totalInvoiceAmount = totalInvoiceAmount.add(saleItem.getPrice());
        }

        if (request.isDelivery() && !request.isGomla()){
            totalInvoiceAmount = totalInvoiceAmount.add(DELIVERY_FEE);
            sale.setDeliveryFee(DELIVERY_FEE);
        } else {
            sale.setDeliveryFee(BigDecimal.ZERO);
        }

        totalDesignFees = calculateTotalDesignFees(request.getItems(), request.isGomla());

        totalInvoiceAmount = totalInvoiceAmount.add(totalDesignFees)
                .subtract(sale.getTotalDiscount())
                .setScale(3, RoundingMode.HALF_UP);

        sale.setDesignFee(totalDesignFees);
        sale.setItems(saleItems);
        sale.setTotalAmount(totalInvoiceAmount);
        sale.setPurchasePrice(totalCost);

        if (request.getCustomerId() != null) {
            Customer customer = customerService.getCustomerById(request.getCustomerId());
            sale.setCustomer(customer);
            sale.setCustomerPhone(customer.getPhoneNumber());
            if (request.isDelivery()){
                sale.setDeliveryTarget(customer.getAddress());
            }

            BigDecimal newBalance = customer.getCurrentBalance().add(sale.getTotalAmount());
            customerService.updateBalance(customer, newBalance);
            sale.setRemainingAmount(totalInvoiceAmount);
            sale.setDeposit(BigDecimal.ZERO);
            sale = saleRepository.save(sale);
            if (request.getDeposit().compareTo(BigDecimal.ZERO) != 0) {
                paymentService.processPayment(customer.getId(), request.getDeposit());
            }

        } else {
            if (request.getDeposit().compareTo(totalInvoiceAmount) > 0){
                throw new NegativeInvoiceException("العربون لا يصلح ان يكون اكبر من قيمة الفاتورة. قيمة الفاتورة = " + totalInvoiceAmount);
            }
            sale.setDeposit(request.getDeposit());
            sale.setRemainingAmount(totalInvoiceAmount.subtract(sale.getDeposit()));
            sale = saleRepository.save(sale);
        }

        for (SaleItem item : sale.getItems()) {
            financialService.createSaleRecord(item);
        }
        log.info("Sale Successfully Created! ID: {}, Total: {}, Remaining: {}",
                sale.getId(), sale.getTotalAmount(), sale.getRemainingAmount());

        return new SaleSummaryDTO(
                sale.getId(),
                sale.getDate(),
                sale.getCustomer() != null ? sale.getCustomer().getName() : sale.getCustomerPhone(),
                sale.getTotalAmount(),
                sale.isGomla(),
                sale.isFacebook()
        );

    }


}
