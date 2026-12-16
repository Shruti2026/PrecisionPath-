package com.precisionpath.catalogue.controller;

import com.precisionpath.catalogue.dto.request.DiagnosticTestRequest;
import com.precisionpath.catalogue.dto.response.DiagnosticTestResponse;
import com.precisionpath.catalogue.service.DiagnosticTestService;

import jakarta.validation.Valid;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/catalogue/tests")
public class DiagnosticTestController {

    private final DiagnosticTestService testService;

    public DiagnosticTestController(DiagnosticTestService testService) {
        this.testService = testService;
    }

    // Create diagnostic test
    @PostMapping
    public ResponseEntity<DiagnosticTestResponse> createTest(
            @Valid @RequestBody DiagnosticTestRequest request) {

        DiagnosticTestResponse response = testService.createTest(request);

        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    // Get all tests
    @GetMapping
    public ResponseEntity<List<DiagnosticTestResponse>> getAllTests() {

        return ResponseEntity.ok(testService.getAllTests());
    }

    // Get active tests
    @GetMapping("/active")
    public ResponseEntity<List<DiagnosticTestResponse>> getActiveTests() {

        return ResponseEntity.ok(testService.getActiveTests());
    }

    // Get test by ID
    @GetMapping("/{id}")
    public ResponseEntity<DiagnosticTestResponse> getTestById(
            @PathVariable Long id) {

        return ResponseEntity.ok(testService.getTestById(id));
    }

    // Get tests by category
    @GetMapping("/category/{categoryId}")
    public ResponseEntity<List<DiagnosticTestResponse>> getTestsByCategory(
            @PathVariable Long categoryId) {

        return ResponseEntity.ok(
                testService.getTestsByCategory(categoryId));
    }

    // Update diagnostic test
    @PutMapping("/{id}")
    public ResponseEntity<DiagnosticTestResponse> updateTest(
            @PathVariable Long id,
            @Valid @RequestBody DiagnosticTestRequest request) {

        return ResponseEntity.ok(testService.updateTest(id, request));
    }

    // Deactivate diagnostic test
    @PatchMapping("/{id}/deactivate")
    public ResponseEntity<DiagnosticTestResponse> deactivateTest(
            @PathVariable Long id) {

        return ResponseEntity.ok(testService.deactivateTest(id));
    }
}
