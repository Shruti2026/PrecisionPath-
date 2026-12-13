package com.precisionpath.identity.service;

import com.precisionpath.identity.dto.response.AuthResponse;
import com.precisionpath.identity.dto.response.UserResponse;
import com.precisionpath.identity.entity.RefreshToken;
import com.precisionpath.identity.entity.UserAccount;
import com.precisionpath.identity.repository.RefreshTokenRepository;
import com.precisionpath.identity.repository.UserAccountRepository;
import com.precisionpath.identity.security.JwtService;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.Base64;

@Service
public class RefreshTokenService {

    private final RefreshTokenRepository refreshTokenRepository;
    private final UserAccountRepository userRepository;
    private final JwtService jwtService;
    private final SecureRandom secureRandom = new SecureRandom();
    private final long expirationDays;

    public RefreshTokenService(
            RefreshTokenRepository refreshTokenRepository,
            UserAccountRepository userRepository,
            JwtService jwtService,
            @Value("${app.jwt.refresh-token-expiration-days:30}")
            long expirationDays) {

        this.refreshTokenRepository = refreshTokenRepository;
        this.userRepository = userRepository;
        this.jwtService = jwtService;
        this.expirationDays = expirationDays;
    }

    @Transactional
    public String createRefreshToken(String userId) {

        byte[] randomBytes = new byte[64];
        secureRandom.nextBytes(randomBytes);

        String rawToken = Base64.getUrlEncoder()
                .withoutPadding()
                .encodeToString(randomBytes);

        RefreshToken token = new RefreshToken();
        token.setUserId(userId);
        token.setTokenHash(hashToken(rawToken));
        token.setExpiresAt(
                LocalDateTime.now().plusDays(expirationDays));

        refreshTokenRepository.save(token);

        return rawToken;
    }

    @Transactional
    public AuthResponse rotateRefreshToken(String rawToken) {

        RefreshToken existingToken = findValidToken(rawToken);

        UserAccount user = userRepository.findById(
                existingToken.getUserId()
        ).orElseThrow(() -> invalidRefreshToken());

        if (!"ACTIVE".equals(user.getStatus())) {
            throw invalidRefreshToken();
        }

        // Revoke the old refresh token.
        existingToken.setRevokedAt(LocalDateTime.now());
        refreshTokenRepository.save(existingToken);

        // Generate a new pair of tokens.
        String accessToken = jwtService.generateAccessToken(
                user.getId(),
                user.getEmail()
        );

        String newRefreshToken = createRefreshToken(user.getId());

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
                newRefreshToken,
                "Bearer",
                jwtService.getExpiration() / 1000,
                userResponse
        );
    }

    @Transactional
    public void revokeRefreshToken(String rawToken) {

        if (rawToken == null || rawToken.isBlank()) {
            return;
        }

        String tokenHash = hashToken(rawToken);

        refreshTokenRepository.findByTokenHash(tokenHash)
                .ifPresent(token -> {
                    if (token.getRevokedAt() == null) {
                        token.setRevokedAt(LocalDateTime.now());
                        refreshTokenRepository.save(token);
                    }
                });
    }

    private RefreshToken findValidToken(String rawToken) {

        if (rawToken == null || rawToken.isBlank()) {
            throw invalidRefreshToken();
        }

        RefreshToken token = refreshTokenRepository
                .findByTokenHash(hashToken(rawToken))
                .orElseThrow(() -> invalidRefreshToken());

        if (token.getRevokedAt() != null
                || !token.getExpiresAt().isAfter(LocalDateTime.now())) {

            throw invalidRefreshToken();
        }

        return token;
    }

    private String hashToken(String token) {

        try {
            MessageDigest digest =
                    MessageDigest.getInstance("SHA-256");

            byte[] hash = digest.digest(
                    token.getBytes(StandardCharsets.UTF_8));

            return Base64.getEncoder().encodeToString(hash);

        } catch (Exception ex) {
            throw new IllegalStateException(
                    "Unable to hash refresh token", ex);
        }
    }

    private ResponseStatusException invalidRefreshToken() {

        return new ResponseStatusException(
                HttpStatus.UNAUTHORIZED,
                "Invalid or expired refresh token"
        );
    }
}