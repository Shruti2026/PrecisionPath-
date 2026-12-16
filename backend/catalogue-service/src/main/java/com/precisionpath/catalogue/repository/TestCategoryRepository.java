package com.precisionpath.catalogue.repository;

import com.precisionpath.catalogue.entity.TestCategory;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface TestCategoryRepository extends JpaRepository<TestCategory, Long> {

    Optional<TestCategory> findByNameIgnoreCase(String name);

    boolean existsByNameIgnoreCase(String name);
}

