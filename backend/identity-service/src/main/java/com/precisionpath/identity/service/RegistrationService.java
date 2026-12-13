
package com.precisionpath.identity.service;

import com.precisionpath.identity.dto.request.RegisterRequest;
import com.precisionpath.identity.dto.response.UserResponse;
import com.precisionpath.identity.entity.Role;
import com.precisionpath.identity.entity.UserAccount;
import com.precisionpath.identity.entity.UserRole;
import com.precisionpath.identity.exception.EmailAlreadyExistsException;
import com.precisionpath.identity.exception.PhoneAlreadyExistsException;
import com.precisionpath.identity.repository.RoleRepository;
import com.precisionpath.identity.repository.UserAccountRepository;
import com.precisionpath.identity.repository.UserRoleRepository;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Locale;

@Service
public class RegistrationService {

    private final UserAccountRepository userRepository;
    private final RoleRepository roleRepository;
    private final UserRoleRepository userRoleRepository;
    private final PasswordEncoder passwordEncoder;

    public RegistrationService(
            UserAccountRepository userRepository,
            RoleRepository roleRepository,
            UserRoleRepository userRoleRepository,
            PasswordEncoder passwordEncoder) {

        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.userRoleRepository = userRoleRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public UserResponse register(RegisterRequest request) {

        String email = request.email().trim().toLowerCase(Locale.ROOT);

        if (userRepository.existsByEmail(email)) {
            throw new EmailAlreadyExistsException(
                    "An account with this email already exists");
        }

        String phone = request.phone() == null
                || request.phone().isBlank()
                ? null : request.phone().trim();

        if (phone != null && userRepository.existsByPhone(phone)) {
            throw new PhoneAlreadyExistsException(
                    "An account with this phone number already exists");
        }

        Role patientRole = roleRepository.findByRoleName("PATIENT")
                .orElseThrow(() -> new IllegalStateException(
                        "PATIENT role is not configured"));

        UserAccount user = new UserAccount();
        user.setFullName(request.fullName().trim());
        user.setEmail(email);
        user.setPhone(phone);
        user.setPasswordHash(
                passwordEncoder.encode(request.password()));
        user.setStatus("ACTIVE");

        UserAccount savedUser = userRepository.save(user);

        userRoleRepository.save(
                new UserRole(savedUser.getId(), patientRole.getId()));

        return new UserResponse(
                savedUser.getId(),
                savedUser.getFullName(),
                savedUser.getEmail(),
                savedUser.getPhone(),
                savedUser.getStatus(),
                savedUser.getCreatedAt()
        );
    }
}
