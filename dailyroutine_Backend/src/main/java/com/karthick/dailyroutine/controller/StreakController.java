package com.karthick.dailyroutine.controller;

import com.karthick.dailyroutine.entity.Streak;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.UserRepository;
import com.karthick.dailyroutine.service.StreakService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.security.Principal;

@RestController
@RequestMapping("/api/streak")
public class StreakController {

    @Autowired
    private StreakService streakService;

    @Autowired
    private UserRepository userRepository;

    @PostMapping("/update")
    public Streak updateStreak(Principal principal) {
        User user = userRepository.findByEmail(principal.getName()).orElseThrow();
        return streakService.updateStreak(user.getId()); // ❌ was hardcoded 1L
    }

    @GetMapping
    public Streak getStreak(Principal principal) {
        User user = userRepository.findByEmail(principal.getName()).orElseThrow();
        return streakService.getStreak(user.getId()); // ❌ was hardcoded 1L
    }
}