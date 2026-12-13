package com.precisionpath.identity.controller;

import com.precisionpath.identity.dto.request.PatientProfileRequest;
import com.precisionpath.identity.dto.response.PatientProfileResponse;
import com.precisionpath.identity.service.PatientProfileService;

import jakarta.validation.Valid;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/profiles")
@PreAuthorize("hasRole('PATIENT')")
public class PatientProfileController {

    private final PatientProfileService patientProfileService;

    public PatientProfileController(
            PatientProfileService patientProfileService) {
        this.patientProfileService = patientProfileService;
    }

    // Create a patient or family member profile
    @PostMapping
    public ResponseEntity<PatientProfileResponse> createProfile(
            @AuthenticationPrincipal String userId,
            @Valid @RequestBody PatientProfileRequest request) {

        PatientProfileResponse response =
                patientProfileService.createProfile(userId, request);

        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    // Get all profiles belonging to the logged-in user
    @GetMapping
    public ResponseEntity<List<PatientProfileResponse>> getAllProfiles(
            @AuthenticationPrincipal String userId) {

        return ResponseEntity.ok(
                patientProfileService.getAllProfiles(userId)
        );
    }

    // Get a particular profile
    @GetMapping("/{id}")
    public ResponseEntity<PatientProfileResponse> getProfile(
            @AuthenticationPrincipal String userId,
            @PathVariable String id) {

        return ResponseEntity.ok(
                patientProfileService.getProfile(userId, id)
        );
    }

    // Update a particular profile
    @PutMapping("/{id}")
    public ResponseEntity<PatientProfileResponse> updateProfile(
            @AuthenticationPrincipal String userId,
            @PathVariable String id,
            @Valid @RequestBody PatientProfileRequest request) {

        return ResponseEntity.ok(
                patientProfileService.updateProfile(
                        userId, id, request
                )
        );
    }
}

