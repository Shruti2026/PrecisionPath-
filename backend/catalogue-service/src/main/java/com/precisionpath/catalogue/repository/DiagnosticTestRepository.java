package com.precisionpath.catalogue.repository;

import com.precisionpath.catalogue.entity.DiagnosticTest;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface DiagnosticTestRepository extends JpaRepository<DiagnosticTest, Long> {

    Optional<DiagnosticTest> findByTestCode(String testCode);

    boolean existsByTestCode(String testCode);

    List<DiagnosticTest> findAllByActiveTrue();

    List<DiagnosticTest> findAllByCategory_Id(Long categoryId);
}

