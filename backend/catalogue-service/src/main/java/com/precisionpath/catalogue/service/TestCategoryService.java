
package com.precisionpath.catalogue.service;

import com.precisionpath.catalogue.dto.CatalogueMapper;
import com.precisionpath.catalogue.dto.request.CategoryRequest;
import com.precisionpath.catalogue.dto.response.CategoryResponse;
import com.precisionpath.catalogue.entity.TestCategory;
import com.precisionpath.catalogue.exception.DuplicateResourceException;
import com.precisionpath.catalogue.exception.ResourceNotFoundException;
import com.precisionpath.catalogue.repository.TestCategoryRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Transactional
public class TestCategoryService {

    private final TestCategoryRepository repository;

    public TestCategoryService(TestCategoryRepository repository) {
        this.repository = repository;
    }

    // Create a new category
    public CategoryResponse createCategory(CategoryRequest request) {

        validateCategoryRequest(request);

        String name = request.getName().trim();

        if (repository.existsByNameIgnoreCase(name)) {
            throw new DuplicateResourceException(
                    "Category already exists: " + name);
        }

        TestCategory category = CatalogueMapper.toEntity(request);

        category.setName(name);
        category.setActive(true);

        TestCategory savedCategory = repository.save(category);

        return CatalogueMapper.toResponse(savedCategory);
    }

    // Get all categories
    @Transactional(readOnly = true)
    public List<CategoryResponse> getAllCategories() {

        return repository.findAll()
                .stream()
                .map(CatalogueMapper::toResponse)
                .toList();
    }

    // Get only active categories
    @Transactional(readOnly = true)
    public List<CategoryResponse> getActiveCategories() {

        return repository.findAll()
                .stream()
                .filter(category ->
                        Boolean.TRUE.equals(category.getActive()))
                .map(CatalogueMapper::toResponse)
                .toList();
    }

    // Get category by ID
    @Transactional(readOnly = true)
    public CategoryResponse getCategoryById(Long id) {

        return CatalogueMapper.toResponse(findCategory(id));
    }

    // Update category
    public CategoryResponse updateCategory(
            Long id, CategoryRequest request) {

        validateCategoryRequest(request);

        TestCategory category = findCategory(id);

        String name = request.getName().trim();

        repository.findByNameIgnoreCase(name)
                .filter(existing ->
                        !existing.getId().equals(id))
                .ifPresent(existing -> {
                    throw new DuplicateResourceException(
                            "Category name already exists: " + name);
                });

        category.setName(name);
        category.setDescription(request.getDescription());

        TestCategory updatedCategory = repository.save(category);

        return CatalogueMapper.toResponse(updatedCategory);
    }

    // Deactivate category instead of deleting it
    public CategoryResponse deactivateCategory(Long id) {

        TestCategory category = findCategory(id);

        category.setActive(false);

        return CatalogueMapper.toResponse(repository.save(category));
    }

    // Find category or throw 404
    private TestCategory findCategory(Long id) {

        if (id == null || id <= 0) {
            throw new IllegalArgumentException(
                    "Category ID must be positive");
        }

        return repository.findById(id)
                .orElseThrow(() ->
                        new ResourceNotFoundException(
                                "Category not found with ID: " + id));
    }

    // Validate incoming request
    private void validateCategoryRequest(CategoryRequest request) {

        if (request == null) {
            throw new IllegalArgumentException(
                    "Category details are required");
        }

        if (request.getName() == null ||
                request.getName().isBlank()) {
            throw new IllegalArgumentException(
                    "Category name is required");
        }
    }
}
