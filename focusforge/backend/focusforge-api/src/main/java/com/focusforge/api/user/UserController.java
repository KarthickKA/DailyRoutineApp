package com.focusforge.api.user;

import com.focusforge.api.auth.AuthDtos.UserProfile;
import jakarta.validation.Valid;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/users/me")
public class UserController {
    private final UserRepository users;

    public UserController(UserRepository users) {
        this.users = users;
    }

    @GetMapping
    UserProfile me(@AuthenticationPrincipal User user) {
        return UserProfile.from(user);
    }

    @PatchMapping
    @Transactional
    UserProfile update(@AuthenticationPrincipal User user, @Valid @RequestBody UpdateProfileRequest request) {
        User managed = users.findById(user.getId()).orElseThrow();
        if (request.displayName() != null && !request.displayName().isBlank()) {
            managed.setDisplayName(request.displayName());
        }
        if (request.timezone() != null && !request.timezone().isBlank()) {
            managed.setTimezone(request.timezone());
        }
        if (request.persona() != null && !request.persona().isBlank()) {
            managed.setPersona(request.persona());
        }
        if (request.coachTone() != null && !request.coachTone().isBlank()) {
            managed.setCoachTone(request.coachTone());
        }
        if (request.focusStyle() != null && !request.focusStyle().isBlank()) {
            managed.setFocusStyle(request.focusStyle());
        }
        return UserProfile.from(managed);
    }

    public record UpdateProfileRequest(
            String displayName,
            String timezone,
            String persona,
            String coachTone,
            String focusStyle
    ) {
    }
}
