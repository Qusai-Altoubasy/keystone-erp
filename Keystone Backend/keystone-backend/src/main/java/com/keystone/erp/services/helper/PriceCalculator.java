package com.keystone.erp.services.helper;

import com.keystone.erp.entities.product.Product;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;

@Service
public class PriceCalculator {

    private static final BigDecimal QTY_DIVISOR = new BigDecimal("100");
    private static final BigDecimal GOMLA_DISCOUNT_DIVISOR = new BigDecimal("2");
    private static final int QTY_SCALE = 4;
    private static final int PRICE_SCALE = 3;
    private static final RoundingMode ROUNDING_MODE = RoundingMode.HALF_UP;

    public BigDecimal calculatePrice(Product product, int qty, boolean isGomla, boolean isGomlaWithPrint) {
        validateInputs(product, qty);

        BigDecimal qtyFactor = calculateQtyFactor(qty);
        BigDecimal unitPrice = product.getPrice();

        BigDecimal finalPrice;

        if (isGomla && !isGomlaWithPrint) {
            finalPrice = calculateGomlaPrice(unitPrice, qtyFactor);
        } else if (isGomla) {
            finalPrice = calculateGomlaWithPrintPrice(unitPrice, qtyFactor);
        } else {
            finalPrice = calculateRegularPrice(unitPrice, qtyFactor);
        }

        return finalPrice.setScale(PRICE_SCALE, ROUNDING_MODE);
    }

    private void validateInputs(Product product, int qty) {
        if (product == null) {
            throw new IllegalArgumentException("Product cannot be null");
        }
        if (product.getPrice() == null || product.getPrice().compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException("Invalid product price");
        }
        if (qty <= 0) {
            throw new IllegalArgumentException("Quantity must be positive");
        }
    }

    private BigDecimal calculateQtyFactor(int qty) {
        return BigDecimal.valueOf(qty)
                .divide(QTY_DIVISOR, QTY_SCALE, ROUNDING_MODE);
    }

    private BigDecimal calculateRegularPrice(BigDecimal unitPrice, BigDecimal qtyFactor) {
        return unitPrice.multiply(qtyFactor);
    }

    private BigDecimal calculateGomlaPrice(BigDecimal unitPrice, BigDecimal qtyFactor) {
        return unitPrice
                .divide(GOMLA_DISCOUNT_DIVISOR, PRICE_SCALE, ROUNDING_MODE)
                .multiply(qtyFactor);
    }

    private BigDecimal calculateGomlaWithPrintPrice(BigDecimal unitPrice, BigDecimal qtyFactor) {
        BigDecimal basePrice = calculateGomlaPrice(unitPrice, qtyFactor);
        BigDecimal ceilFactor = qtyFactor.setScale(0, RoundingMode.CEILING);
        return basePrice.add(ceilFactor);
    }
}