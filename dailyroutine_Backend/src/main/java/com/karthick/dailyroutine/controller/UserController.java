package com.karthick.dailyroutine.controller;

import com.karthick.dailyroutine.dto.LoginRequest;
import com.karthick.dailyroutine.entity.Streak;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.UserRepository;
import com.karthick.dailyroutine.service.TaskService;
import com.karthick.dailyroutine.service.StreakService;
import com.karthick.dailyroutine.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/users")
public class UserController {

    @Autowired
    private UserService userService;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private TaskService taskService;

    @Autowired
    private StreakService streakService;

    @PostMapping("/register")
    public User register(@RequestBody User user) {
        return userService.registerUser(user);
    }

    @PostMapping("/login")
    public String login(@RequestBody LoginRequest request) {
        return userService.loginUser(request.getEmail(), request.getPassword());
    }

    // GET full profile with stats
    @GetMapping("/profile")
    public Map<String, Object> getProfile(Principal principal) {

        User user = userRepository.findByEmail(principal.getName()).orElseThrow();

        // Task stats
        Map<String, Long> taskStats = taskService.getTaskStats(user);

        // Streak info
        Streak streak = streakService.getStreak(user.getId());

        Map<String, Object> profile = new HashMap<>();
        profile.put("name",          user.getName());
        profile.put("email",         user.getEmail());
        profile.put("totalTasks",    taskStats.get("total"));
        profile.put("completedTasks",taskStats.get("completed"));
        profile.put("pendingTasks",  taskStats.get("pending"));
        profile.put("currentStreak", streak != null ? streak.getCurrentStreak() : 0);
        profile.put("longestStreak", streak != null ? streak.getLongestStreak() : 0);

        return profile;
    }
}
