package com.focusforge.api.admin;

import com.focusforge.api.auth.AuthDtos.UserProfile;
import com.focusforge.api.user.UserRepository;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/admin")
@PreAuthorize("hasRole('ADMIN')")
public class AdminController {
    private final UserRepository users;

    public AdminController(UserRepository users) {
        this.users = users;
    }

    @GetMapping("/users")
    List<UserProfile> users(@RequestParam(required = false) String q) {
        return users.findAll().stream()
                .filter(user -> q == null
                        || user.getEmail().toLowerCase().contains(q.toLowerCase())
                        || user.getDisplayName().toLowerCase().contains(q.toLowerCase()))
                .limit(50)
                .map(UserProfile::from)
                .toList();
    }

    @GetMapping("/metrics")
    Map<String, Object> metrics() {
        return Map.of(
                "users", users.count(),
                "moderationQueue", 0,
                "aiCostCentsToday", 0,
                "notificationFailuresToday", 0
        );
    }
}

