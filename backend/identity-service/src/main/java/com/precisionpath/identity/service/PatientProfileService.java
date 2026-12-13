package com.precisionpath.identity.service;

import com.precisionpath.identity.dto.request.PatientProfileRequest;
import com.precisionpath.identity.dto.response.PatientProfileResponse;
import com.precisionpath.identity.entity.PatientProfile;
import com.precisionpath.identity.exception.PatientProfileNotFoundException;
import com.precisionpath.identity.repository.PatientProfileRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class PatientProfileService {

    private final PatientProfileRepository patientProfileRepository;

    public PatientProfileService(
            PatientProfileRepository patientProfileRepository) {
        this.patientProfileRepository = patientProfileRepository;
    }

    @Transactional
    public PatientProfileResponse createProfile(
            String userId,
            PatientProfileRequest request) {

        PatientProfile profile = new PatientProfile();

        profile.setUserId(userId);
        profile.setFullName(request.fullName().trim());
        profile.setDateOfBirth(request.dateOfBirth());
        profile.setGender(request.gender());
        profile.setRelationship(request.relationship());
        profile.setBloodGroup(request.bloodGroup());

        PatientProfile savedProfile =
                patientProfileRepository.save(profile);

        return PatientProfileResponse.from(savedProfile);
    }

    @Transactional(readOnly = true)
    public List<PatientProfileResponse> getAllProfiles(String userId) {

        return patientProfileRepository.findAllByUserId(userId)
                .stream()
                .map(PatientProfileResponse::from)
                .toList();
    }

    @Transactional(readOnly = true)
    public PatientProfileResponse getProfile(
            String userId,
            String profileId) {

        PatientProfile profile = getOwnedProfile(userId, profileId);

        return PatientProfileResponse.from(profile);
    }

    @Transactional
    public PatientProfileResponse updateProfile(
            String userId,
            String profileId,
            PatientProfileRequest request) {

        PatientProfile profile = getOwnedProfile(userId, profileId);

        profile.setFullName(request.fullName().trim());
        profile.setDateOfBirth(request.dateOfBirth());
        profile.setGender(request.gender());
        profile.setRelationship(request.relationship());
        profile.setBloodGroup(request.bloodGroup());

        PatientProfile updatedProfile =
                patientProfileRepository.save(profile);

        return PatientProfileResponse.from(updatedProfile);
    }

    private PatientProfile getOwnedProfile(
            String userId,
            String profileId) {

        return patientProfileRepository
                .findByIdAndUserId(profileId, userId)
                .orElseThrow(() ->
                        new PatientProfileNotFoundException(
                                "Patient profile not found"
                        )
                );
    }
}

