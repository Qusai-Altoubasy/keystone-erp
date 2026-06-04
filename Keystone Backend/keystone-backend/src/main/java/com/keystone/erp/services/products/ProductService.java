package com.keystone.erp.services.products;

import com.keystone.erp.dto.product.ProductLookupDTO;
import com.keystone.erp.dto.analytics.ProductsRiskDTO;
import com.keystone.erp.entities.product.Product;
import com.keystone.erp.exceptions.ProductNotFoundException;
import com.keystone.erp.repositories.product.ProductRepository;
import com.keystone.erp.services.helper.PriceCalculator;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;


@Slf4j
@Service
@RequiredArgsConstructor
public class ProductService {

    private final ProductRepository productRepository;
    private final PriceCalculator priceCalculator;

    public List<ProductLookupDTO> getProductsLookup() {
        log.info("Fetching lightweight product lookup list");
        return productRepository.findAll()
                .stream()
                .map(p ->
                        new ProductLookupDTO(p.getId(), p.getName())
                ).toList();
    }

    public List<Product> getAllProducts() {
        log.info("Fetching all products ordered by quantity ascending");
        return productRepository.findAllByOrderByQuantityAsc();
    }

    public Product getById(Long id) {
        log.debug("Searching for product by ID: {}", id);
        return productRepository.findById(id)
                .orElseThrow(()-> new ProductNotFoundException(id.toString()));
    }

    @Transactional
    public Product saveProduct(Product product) {
        log.info("Saving new product: {}", product.getName());
        if (product.getPrice() == null) product.setPrice(BigDecimal.ZERO);
        if (product.getPurchasePrice() == null) product.setPurchasePrice(BigDecimal.ZERO);
        return productRepository.save(product);
    }

    @Transactional
    public void  deleteById(Long id){
        log.warn("Attempting to delete product with ID: {}", id);

        if (!productRepository.existsById(id)) {
            throw new ProductNotFoundException(id.toString());
        }

        productRepository.deleteById(id);
        log.info("Product with ID {} deleted successfully", id);
    }

    @Transactional
    public Product updateProductDetails(Long id, BigDecimal price, Integer quantity, BigDecimal purchasePrice) {
        log.info("Updating product details for: {}", id);
        Product product = getById(id);

        if (price != null) {
            log.debug("Updating price for {}: {} -> {}", id, product.getPrice(), price);
            product.setPrice(price);
        }
        if (quantity != null) {
            log.debug("Updating quantity for {}: {} -> {}", id, product.getQuantity(), quantity);
            product.setQuantity(quantity);
        }
        if (purchasePrice != null) {
            log.debug("Updating purchase price for {}: {} -> {}", id, product.getPurchasePrice(), purchasePrice);
            product.setPurchasePrice(purchasePrice);
        }

        return productRepository.save(product);
    }

    @Transactional
    public BigDecimal calculateProductPrice(Long id, int qty, boolean isGomla, boolean isGomlaWithPrint) {
        Product product = getById(id);

        log.info("Calculating price for product: {} with qty: {}", id, qty);
        return priceCalculator.calculatePrice(product, qty, isGomla, isGomlaWithPrint);
    }

    // Helper Method for analytics
    public List<ProductsRiskDTO> getRisk1m() {
        return productRepository.getRisk1m();
    }

}