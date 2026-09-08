package com.focusforge.api.auth;

import com.focusforge.api.user.User;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.util.Set;
import java.util.UUID;

public final class AuthDtos {
    private AuthDtos() {
    }

    public record RegisterRequest(
            @Email @NotBlank String email,
            @Size(min = 10, message = "Password must be at least 10 characters") String password,
            @NotBlank String displayName,
            @NotBlank String timezone
    ) {
    }

    public record LoginRequest(@Email @NotBlank String email, @NotBlank String password) {
    }

    public record AuthResponse(
            String accessToken,
            String tokenType,
            long expiresInSeconds,
            UserProfile user
    ) {
    }

    public record UserProfile(
            UUID id,
            String email,
            String displayName,
            String timezone,
            String persona,
            String coachTone,
            Set<String> roles
    ) {
        public static UserProfile from(User user) {
            return new UserProfile(
                    user.getId(),
                    user.getEmail(),
                    user.getDisplayName(),
                    user.getTimezone(),
                    user.getPersona(),
                    user.getCoachTone(),
                    user.getRoles()
            );
        }
    }
}

