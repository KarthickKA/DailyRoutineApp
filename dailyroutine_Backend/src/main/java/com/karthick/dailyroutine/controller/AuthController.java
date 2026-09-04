package com.karthick.dailyroutine.controller;

import com.karthick.dailyroutine.dto.LoginRequest;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.UserRepository;
import com.karthick.dailyroutine.security.JwtUtil;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private JwtUtil jwtUtil;

    @Autowired
    private BCryptPasswordEncoder passwordEncoder;

    @PostMapping("/login")
    public ResponseEntity<?> login(@Valid @RequestBody LoginDto request) {

        var userOptional = userRepository.findByEmail(request.email());

        if (userOptional.isEmpty()
                || !passwordEncoder.matches(request.password(), userOptional.get().getPassword())) {
            return ResponseEntity.status(401)
                    .body(Map.of("error", "Invalid credentials"));
        }

        User user = userOptional.get();
        String token = jwtUtil.generateToken(user.getEmail());
        return ResponseEntity.ok(Map.of("token", token));
    }

    @GetMapping("/test")
    public String test() {
        return "Auth working";
    }

    public record LoginDto(
            @NotBlank @Email String email,
            @NotBlank @Size(min = 1, max = 128) String password
    ) {}
}
