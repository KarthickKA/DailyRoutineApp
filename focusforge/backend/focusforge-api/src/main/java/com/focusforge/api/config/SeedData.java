package com.focusforge.api.config;

import com.focusforge.api.productivity.Challenge;
import com.focusforge.api.productivity.ChallengeRepository;
import com.focusforge.api.user.User;
import com.focusforge.api.user.UserRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.time.LocalDate;
import java.util.Set;

@Configuration
public class SeedData {
    @Bean
    CommandLineRunner seedFocusForge(UserRepository users,
                                     ChallengeRepository challenges,
                                     PasswordEncoder passwordEncoder) {
        return args -> {
            if (users.findByEmailIgnoreCase("demo@focusforge.app").isEmpty()) {
                User demo = User.registered(
                        "demo@focusforge.app",
                        passwordEncoder.encode("FocusForge123!"),
                        "Demo Founder",
                        "Asia/Calcutta"
                );
                demo.setStatus("ACTIVE");
                demo.setEmailVerified(true);
                users.save(demo);
            }

            if (users.findByEmailIgnoreCase("admin@focusforge.app").isEmpty()) {
                User admin = User.registered(
                        "admin@focusforge.app",
                        passwordEncoder.encode("FocusForge123!"),
                        "FocusForge Admin",
                        "UTC"
                );
                admin.setStatus("ACTIVE");
                admin.setEmailVerified(true);
                admin.setRoles(Set.of("USER", "ADMIN"));
                users.save(admin);
            }

            if (challenges.count() == 0) {
                challenges.save(Challenge.publicChallenge(
                        "21-Day Deep Work Sprint",
                        "Complete at least one focused session daily for 21 days.",
                        "FOCUS",
                        LocalDate.now(),
                        LocalDate.now().plusDays(20),
                        1200
                ));
                challenges.save(Challenge.publicChallenge(
                        "Build a Learning Streak",
                        "Log one intentional learning session every day for two weeks.",
                        "LEARNING",
                        LocalDate.now(),
                        LocalDate.now().plusDays(13),
                        800
                ));
            }
        };
    }
}

