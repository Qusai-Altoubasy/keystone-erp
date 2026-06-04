package com.keystone.erp.repositories.Financial;

import com.keystone.erp.entities.financial.Financial;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface FinancialRepository extends JpaRepository<Financial, Long> {

    @Query("SELECT f FROM Financial f WHERE f.id = 1")
    Optional<Financial> getMainTreasury();
}