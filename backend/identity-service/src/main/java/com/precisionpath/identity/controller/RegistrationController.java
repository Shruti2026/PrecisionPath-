package com.precisionpath.identity.controller;

import com.precisionpath.identity.dto.request.RegisterRequest;
import com.precisionpath.identity.dto.request.LoginRequest;
import com.precisionpath.identity.dto.request.RefreshTokenRequest;
import com.precisionpath.identity.dto.response.UserResponse;
import com.precisionpath.identity.dto.response.AuthResponse;
import com.precisionpath.identity.service.LoginService;
import com.precisionpath.identity.service.RegistrationService;
import com.precisionpath.identity.service.RefreshTokenService;

import jakarta.validation.Valid;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/auth")
public class RegistrationController {

    private final RegistrationService registrationService;
    private final LoginService loginService;
    private final RefreshTokenService refreshTokenService;

    public RegistrationController(
            RegistrationService registrationService,
            LoginService loginService,
            RefreshTokenService refreshTokenService) {

        this.registrationService = registrationService;
        this.loginService = loginService;
        this.refreshTokenService = refreshTokenService;
    }

    @PostMapping("/register")
    public ResponseEntity<UserResponse> register(
            @Valid @RequestBody RegisterRequest request) {

        UserResponse response = registrationService.register(request);

        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(
            @Valid @RequestBody LoginRequest request) {

        return ResponseEntity.ok(loginService.login(request));
    }

    @PostMapping("/refresh")
    public ResponseEntity<AuthResponse> refresh(
            @Valid @RequestBody RefreshTokenRequest request) {

        return ResponseEntity.ok(
                refreshTokenService.rotateRefreshToken(
                        request.refreshToken()
                )
        );
    }

    @PostMapping("/logout")
    public ResponseEntity<Void> logout(
            @Valid @RequestBody RefreshTokenRequest request) {

        refreshTokenService.revokeRefreshToken(
                request.refreshToken()
        );

        return ResponseEntity.noContent().build();
    }
}