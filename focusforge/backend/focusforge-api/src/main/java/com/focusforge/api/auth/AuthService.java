package com.focusforge.api.auth;

import com.focusforge.api.user.User;
import com.focusforge.api.user.UserRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import static com.focusforge.api.auth.AuthDtos.AuthResponse;
import static com.focusforge.api.auth.AuthDtos.LoginRequest;
import static com.focusforge.api.auth.AuthDtos.RegisterRequest;
import static com.focusforge.api.auth.AuthDtos.UserProfile;

@Service
public class AuthService {
    private final UserRepository users;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final long accessMinutes;

    public AuthService(UserRepository users,
                       PasswordEncoder passwordEncoder,
                       JwtService jwtService,
                       @Value("${focusforge.jwt.access-token-minutes}") long accessMinutes) {
        this.users = users;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.accessMinutes = accessMinutes;
    }

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        users.findByEmailIgnoreCase(request.email()).ifPresent(user -> {
            throw new IllegalArgumentException("Email is already registered");
        });

        User user = User.registered(
                request.email(),
                passwordEncoder.encode(request.password()),
                request.displayName(),
                request.timezone()
        );
        user.setStatus("ACTIVE");
        user.setEmailVerified(true);
        users.save(user);
        return issue(user);
    }

    @Transactional(readOnly = true)
    public AuthResponse login(LoginRequest request) {
        User user = users.findByEmailIgnoreCase(request.email())
                .orElseThrow(() -> new BadCredentialsException("Invalid email or password"));
        if (!passwordEncoder.matches(request.password(), user.getPasswordHash())) {
            throw new BadCredentialsException("Invalid email or password");
        }
        if (!"ACTIVE".equals(user.getStatus())) {
            throw new BadCredentialsException("Account is not active");
        }
        return issue(user);
    }

    private AuthResponse issue(User user) {
        return new AuthResponse(
                jwtService.generate(user),
                "Bearer",
                accessMinutes * 60,
                UserProfile.from(user)
        );
    }
}

