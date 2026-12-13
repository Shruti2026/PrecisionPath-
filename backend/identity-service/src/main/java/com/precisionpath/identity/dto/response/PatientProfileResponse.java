package com.precisionpath.identity.dto.response;

import com.precisionpath.identity.entity.PatientProfile;

import java.time.LocalDate;
import java.time.LocalDateTime;

public record PatientProfileResponse(
        String id,
        String fullName,
        LocalDate dateOfBirth,
        String gender,
        String relationship,
        String bloodGroup,
        LocalDateTime createdAt,
        LocalDateTime updatedAt
) {

    public static PatientProfileResponse from(
            PatientProfile profile
    ) {
        return new PatientProfileResponse(
                profile.getId(),
                profile.getFullName(),
                profile.getDateOfBirth(),
                profile.getGender(),
                profile.getRelationship(),
                profile.getBloodGroup(),
                profile.getCreatedAt(),
                profile.getUpdatedAt()
        );
    }
}
