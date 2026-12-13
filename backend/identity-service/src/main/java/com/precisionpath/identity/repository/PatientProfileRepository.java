package com.precisionpath.identity.repository;

import com.precisionpath.identity.entity.PatientProfile;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PatientProfileRepository
        extends JpaRepository<PatientProfile, String> {

    List<PatientProfile> findAllByUserId(String userId);

    Optional<PatientProfile> findByIdAndUserId(
            String id, String userId
    );
}

