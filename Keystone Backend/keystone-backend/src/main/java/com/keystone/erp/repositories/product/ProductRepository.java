package com.keystone.erp.repositories.product;

import com.keystone.erp.dto.analytics.ProductsRiskDTO;
import com.keystone.erp.entities.product.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductRepository extends JpaRepository<Product, Long> {

    List<Product> findAllByOrderByQuantityAsc();

    @Query(value = "select * from inventory_risk_1m", nativeQuery = true)
    List<ProductsRiskDTO> getRisk1m();
}