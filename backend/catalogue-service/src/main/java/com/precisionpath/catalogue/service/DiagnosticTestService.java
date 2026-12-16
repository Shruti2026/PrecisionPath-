package com.precisionpath.catalogue.service;

import com.precisionpath.catalogue.dto.CatalogueMapper;
import com.precisionpath.catalogue.dto.request.DiagnosticTestRequest;
import com.precisionpath.catalogue.dto.response.DiagnosticTestResponse;

import com.precisionpath.catalogue.entity.DiagnosticTest;
import com.precisionpath.catalogue.entity.TestCategory;

import com.precisionpath.catalogue.exception.DuplicateResourceException;
import com.precisionpath.catalogue.exception.ResourceNotFoundException;

import com.precisionpath.catalogue.repository.DiagnosticTestRepository;
import com.precisionpath.catalogue.repository.TestCategoryRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;

@Service
@Transactional
public class DiagnosticTestService {

    private final DiagnosticTestRepository testRepository;
    private final TestCategoryRepository categoryRepository;

    public DiagnosticTestService(
            DiagnosticTestRepository testRepository,
            TestCategoryRepository categoryRepository) {

        this.testRepository = testRepository;
        this.categoryRepository = categoryRepository;
    }

    // Create diagnostic test
    public DiagnosticTestResponse createTest(
            DiagnosticTestRequest request) {

        validateTest(request);

        String testCode = request.getTestCode()
                .trim()
                .toUpperCase();

        if (testRepository.existsByTestCode(testCode)) {
            throw new DuplicateResourceException(
                    "Diagnostic test code already exists: " + testCode);
        }

        TestCategory category =
                getActiveCategory(request.getCategoryId());

        DiagnosticTest test = CatalogueMapper.toEntity(request);

        test.setTestCode(testCode);
        test.setName(request.getName().trim());
        test.setCategory(category);
        test.setActive(true);

        DiagnosticTest savedTest = testRepository.save(test);

        return CatalogueMapper.toResponse(savedTest);
    }

    // Get all diagnostic tests
    @Transactional(readOnly = true)
    public List<DiagnosticTestResponse> getAllTests() {

        return testRepository.findAll()
                .stream()
                .map(CatalogueMapper::toResponse)
                .toList();
    }

    // Get active diagnostic tests
    @Transactional(readOnly = true)
    public List<DiagnosticTestResponse> getActiveTests() {

        return testRepository.findAllByActiveTrue()
                .stream()
                .map(CatalogueMapper::toResponse)
                .toList();
    }

    // Get diagnostic test by ID
    @Transactional(readOnly = true)
    public DiagnosticTestResponse getTestById(Long id) {

        return CatalogueMapper.toResponse(findTest(id));
    }

    // Get tests by category
    @Transactional(readOnly = true)
    public List<DiagnosticTestResponse> getTestsByCategory(
            Long categoryId) {

        getActiveCategory(categoryId);

        return testRepository.findAllByCategory_Id(categoryId)
                .stream()
                .filter(test -> Boolean.TRUE.equals(test.getActive()))
                .map(CatalogueMapper::toResponse)
                .toList();
    }

    // Update diagnostic test
    public DiagnosticTestResponse updateTest(
            Long id,
            DiagnosticTestRequest request) {

        validateTest(request);

        DiagnosticTest existingTest = findTest(id);

        String newTestCode = request.getTestCode()
                .trim()
                .toUpperCase();

        testRepository.findByTestCode(newTestCode)
                .filter(test ->
                        !test.getId().equals(id))
                .ifPresent(test -> {
                    throw new DuplicateResourceException(
                            "Diagnostic test code already exists: "
                                    + newTestCode);
                });

        TestCategory category =
                getActiveCategory(request.getCategoryId());

        existingTest.setTestCode(newTestCode);
        existingTest.setName(request.getName().trim());
        existingTest.setDescription(request.getDescription());
        existingTest.setCategory(category);
        existingTest.setPrice(request.getPrice());
        existingTest.setSampleType(request.getSampleType());

        existingTest.setPreparationInstructions(
                request.getPreparationInstructions());

        existingTest.setEstimatedTurnaroundHours(
                request.getEstimatedTurnaroundHours());

        existingTest.setDurationMinutes(
                request.getDurationMinutes());

        existingTest.setFastingRequired(
                request.getFastingRequired());

        existingTest.setPrescriptionRequired(
                request.getPrescriptionRequired());

        DiagnosticTest updatedTest =
                testRepository.save(existingTest);

        return CatalogueMapper.toResponse(updatedTest);
    }

    // Deactivate diagnostic test
    public DiagnosticTestResponse deactivateTest(Long id) {

        DiagnosticTest test = findTest(id);

        test.setActive(false);

        return CatalogueMapper.toResponse(
                testRepository.save(test));
    }

    // Find test or throw 404
    private DiagnosticTest findTest(Long id) {

        if (id == null || id <= 0) {
            throw new IllegalArgumentException(
                    "Diagnostic test ID must be positive");
        }

        return testRepository.findById(id)
                .orElseThrow(() ->
                        new ResourceNotFoundException(
                                "Diagnostic test not found with ID: " + id));
    }

    // Find active category
    private TestCategory getActiveCategory(Long categoryId) {

        if (categoryId == null || categoryId <= 0) {
            throw new IllegalArgumentException(
                    "A valid category ID is required");
        }

        TestCategory category = categoryRepository.findById(categoryId)
                .orElseThrow(() ->
                        new ResourceNotFoundException(
                                "Category not found with ID: " + categoryId));

        if (!Boolean.TRUE.equals(category.getActive())) {
            throw new IllegalArgumentException(
                    "Cannot assign a test to an inactive category");
        }

        return category;
    }

    // Validate diagnostic test request
    private void validateTest(DiagnosticTestRequest request) {

        if (request == null) {
            throw new IllegalArgumentException(
                    "Diagnostic test details are required");
        }

        if (request.getTestCode() == null ||
                request.getTestCode().isBlank()) {
            throw new IllegalArgumentException(
                    "Test code is required");
        }

        if (request.getName() == null ||
                request.getName().isBlank()) {
            throw new IllegalArgumentException(
                    "Test name is required");
        }

        if (request.getPrice() == null ||
                request.getPrice().compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException(
                    "Price must be greater than zero");
        }

        if (request.getDurationMinutes() != null &&
                request.getDurationMinutes() <= 0) {
            throw new IllegalArgumentException(
                    "Duration must be greater than zero");
        }

        if (request.getEstimatedTurnaroundHours() != null &&
                request.getEstimatedTurnaroundHours() <= 0) {
            throw new IllegalArgumentException(
                    "Turnaround hours must be greater than zero");
        }

        if (request.getCategoryId() == null ||
                request.getCategoryId() <= 0) {
            throw new IllegalArgumentException(
                    "A valid category ID is required");
        }
    }
}
