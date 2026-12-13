package com.precisionpath.identity.dto.response;

import java.time.LocalDateTime;

public record UserResponse(
        String id,
        String fullName,
        String email,
        String phone,
        String status,
        LocalDateTime createdAt
) {}

