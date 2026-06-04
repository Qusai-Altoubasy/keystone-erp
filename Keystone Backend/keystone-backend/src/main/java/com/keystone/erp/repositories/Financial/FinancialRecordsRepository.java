package com.keystone.erp.repositories.Financial;

import com.keystone.erp.entities.financial.FinancialRecords;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface FinancialRecordsRepository extends JpaRepository<FinancialRecords, Long> {

    Optional<FinancialRecords> findBySaleItemId(Long saleItemId);

    List<FinancialRecords> findByDateTimeBetweenOrderByDateTimeDesc(LocalDateTime start, LocalDateTime end);
}