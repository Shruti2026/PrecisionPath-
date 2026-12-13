package com.precisionpath.identity.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Past;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;

public record PatientProfileRequest(

        @NotBlank(message = "Full name is required")
        @Size(max = 150, message = "Full name cannot exceed 150 characters")
        String fullName,

        @Past(message = "Date of birth must be in the past")
        LocalDate dateOfBirth,

        @Size(max = 30, message = "Gender cannot exceed 30 characters")
        String gender,

        @Size(max = 50, message = "Relationship cannot exceed 50 characters")
        String relationship,

        @Size(max = 10, message = "Blood group cannot exceed 10 characters")
        String bloodGroup

) {}
