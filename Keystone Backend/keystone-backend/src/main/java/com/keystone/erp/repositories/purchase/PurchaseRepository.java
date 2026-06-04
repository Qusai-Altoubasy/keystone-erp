package com.keystone.erp.repositories.purchase;


import com.keystone.erp.dto.purchase.PurchaseDetailResponse;
import com.keystone.erp.entities.purchase.Purchase;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface PurchaseRepository extends JpaRepository<Purchase, Long> {

    @Query("SELECT p.id as id, p.date as date, p.totalCost as totalCost FROM Purchase p " +
            "WHERE p.date BETWEEN :start AND :end ORDER BY p.date DESC")
    List<PurchaseDetailResponse> findByDateBetweenOrderByDateDesc(@Param("start") LocalDateTime start, @Param("end") LocalDateTime end);

    @Query("SELECT p FROM Purchase p JOIN FETCH p.items i JOIN FETCH i.product WHERE p.id = :id")
    Optional<Purchase> findByIdWithDetails(@Param("id") Long id);
}
