package com.precisionpath.catalogue.dto;

import com.precisionpath.catalogue.dto.request.CategoryRequest;
import com.precisionpath.catalogue.dto.request.DiagnosticTestRequest;
import com.precisionpath.catalogue.dto.response.CategoryResponse;
import com.precisionpath.catalogue.dto.response.DiagnosticTestResponse;
import com.precisionpath.catalogue.entity.DiagnosticTest;
import com.precisionpath.catalogue.entity.TestCategory;

public final class CatalogueMapper {

    private CatalogueMapper() {
    }

    // Category Request -> Entity
    public static TestCategory toEntity(CategoryRequest request) {

        TestCategory category = new TestCategory();

        category.setName(request.getName());
        category.setDescription(request.getDescription());

        return category;
    }

    // Category Entity -> Response
    public static CategoryResponse toResponse(TestCategory category) {

        return new CategoryResponse(
                category.getId(),
                category.getName(),
                category.getDescription(),
                category.getActive(),
                category.getCreatedAt(),
                category.getUpdatedAt()
        );
    }

    // Diagnostic Test Request -> Entity
    public static DiagnosticTest toEntity(
            DiagnosticTestRequest request) {

        DiagnosticTest test = new DiagnosticTest();

        test.setTestCode(request.getTestCode());
        test.setName(request.getName());
        test.setDescription(request.getDescription());
        test.setPrice(request.getPrice());
        test.setSampleType(request.getSampleType());
        test.setPreparationInstructions(
                request.getPreparationInstructions());
        test.setEstimatedTurnaroundHours(
                request.getEstimatedTurnaroundHours());
        test.setDurationMinutes(request.getDurationMinutes());
        test.setFastingRequired(request.getFastingRequired());
        test.setPrescriptionRequired(
                request.getPrescriptionRequired());

        return test;
    }

    // Diagnostic Test Entity -> Response
    public static DiagnosticTestResponse toResponse(
            DiagnosticTest test) {

        return new DiagnosticTestResponse(
                test.getId(),
                test.getTestCode(),
                test.getName(),
                test.getDescription(),
                test.getCategory().getId(),
                test.getCategory().getName(),
                test.getPrice(),
                test.getSampleType(),
                test.getPreparationInstructions(),
                test.getEstimatedTurnaroundHours(),
                test.getDurationMinutes(),
                test.getFastingRequired(),
                test.getPrescriptionRequired(),
                test.getActive(),
                test.getCreatedAt(),
                test.getUpdatedAt()
        );
    }
}
