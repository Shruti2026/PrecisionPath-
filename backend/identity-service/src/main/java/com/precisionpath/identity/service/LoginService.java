package com.precisionpath.identity.service;

import com.precisionpath.identity.dto.request.LoginRequest;
import com.precisionpath.identity.dto.response.AuthResponse;
import com.precisionpath.identity.dto.response.UserResponse;
import com.precisionpath.identity.entity.UserAccount;
import com.precisionpath.identity.repository.UserAccountRepository;
import com.precisionpath.identity.security.JwtService;

import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Locale;

@Service
public class LoginService {

    private final UserAccountRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final RefreshTokenService refreshTokenService;

    public LoginService(
            UserAccountRepository userRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService,
            RefreshTokenService refreshTokenService) {

        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.refreshTokenService = refreshTokenService;
    }

    @Transactional
    public AuthResponse login(LoginRequest request) {

        String email = request.email()
                .trim()
                .toLowerCase(Locale.ROOT);

        UserAccount user = userRepository.findByEmail(email)
                .orElseThrow(() -> new BadCredentialsException(
                        "Invalid email or password"));

        if (!"ACTIVE".equals(user.getStatus())) {
            throw new BadCredentialsException(
                    "Invalid email or password");
        }

        if (!passwordEncoder.matches(
                request.password(), user.getPasswordHash())) {

            throw new BadCredentialsException(
                    "Invalid email or password");
        }

        String accessToken = jwtService.generateAccessToken(
                user.getId(), user.getEmail());

        String refreshToken =
                refreshTokenService.createRefreshToken(user.getId());

        UserResponse userResponse = new UserResponse(
                user.getId(),
                user.getFullName(),
                user.getEmail(),
                user.getPhone(),
                user.getStatus(),
                user.getCreatedAt()
        );

        return new AuthResponse(
                accessToken,
                refreshToken,
                "Bearer",
                jwtService.getExpiration() / 1000,
                userResponse
        );
    }
}

