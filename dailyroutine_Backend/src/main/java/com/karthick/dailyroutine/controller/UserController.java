package com.karthick.dailyroutine.controller;

import com.karthick.dailyroutine.dto.LoginRequest;
import com.karthick.dailyroutine.entity.Streak;
import com.karthick.dailyroutine.entity.Task;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.entity.UserDailyChallenge;
import com.karthick.dailyroutine.repository.TaskRepository;
import com.karthick.dailyroutine.repository.UserDailyChallengeRepository;
import com.karthick.dailyroutine.repository.UserRepository;
import com.karthick.dailyroutine.service.BadgeService;
import com.karthick.dailyroutine.service.HabitService;
import com.karthick.dailyroutine.service.TaskService;
import com.karthick.dailyroutine.service.StreakService;
import com.karthick.dailyroutine.service.UserService;
import com.karthick.dailyroutine.service.XpService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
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

    @Autowired
    private HabitService habitService;

    @Autowired
    private BadgeService badgeService;

    @Autowired
    private XpService xpService;

    @Autowired
    private UserDailyChallengeRepository userChallengeRepository;

    @Autowired
    private TaskRepository taskRepository;

    public static final int STREAK_FREEZE_COST = 20;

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
        profile.put("xp",            user.getXp());
        profile.put("level",         user.getLevel());
        profile.put("gems",          user.getGems());
        profile.put("xpGoal",        user.getXpGoal());
        profile.put("streakFreezes", user.getStreakFreezes());
        profile.put("avatar",        user.getAvatar());
        profile.put("todayXp",       xpService.todayXp(user.getId()));
        profile.put("habits",        habitService.getHabits(user).size());
        profile.put("badges",        badgeService.getBadges(user));

        // Recent wins: honest reflections the user wrote when finishing challenges
        List<Map<String, Object>> wins = new ArrayList<>();
        for (UserDailyChallenge udc : userChallengeRepository
                .findByUserIdAndCompletedTrueAndReflectionNotNullAndAssignedDateGreaterThanEqualOrderByAssignedDateDesc(
                        user.getId(), LocalDate.now().minusDays(14))) {
            Map<String, Object> win = new HashMap<>();
            win.put("date", udc.getAssignedDate().toString());
            win.put("reflection", udc.getReflection());
            wins.add(win);
        }

        // plus honest notes written when completing tasks (same win log)
        for (Task t : taskRepository
                .findByUserAndCompletedTrueAndCompletionNoteNotNullAndCompletedAtGreaterThanEqual(
                        user, LocalDate.now().minusDays(14))) {
            Map<String, Object> win = new HashMap<>();
            win.put("date", t.getCompletedAt().toString());
            win.put("reflection", t.getCompletionNote());
            wins.add(win);
        }
        wins.sort((a, b) -> String.valueOf(b.get("date"))
                .compareTo(String.valueOf(a.get("date"))));
        profile.put("recentWins", wins);

        return profile;
    }

    // Award XP (e.g. pomodoro focus sessions) — also grants gems + logs activity
    @PutMapping("/xp")
    public Map<String, Object> addXp(@RequestBody Map<String, Integer> body, Principal principal) {
        int amount = body.getOrDefault("amount", 0);
        User user = userRepository.findByEmail(principal.getName()).orElseThrow();
        xpService.award(user, Math.max(0, amount), "FOCUS");
        return Map.of(
                "xp", user.getXp(),
                "level", user.getLevel(),
                "gems", user.getGems()
        );
    }

    // Set daily XP goal (Duolingo-style)
    @PutMapping("/xp-goal")
    public Map<String, Object> setXpGoal(@RequestBody Map<String, Integer> body, Principal principal) {
        int goal = body.getOrDefault("goal", 20);
        goal = Math.max(5, Math.min(goal, 200));
        User user = userRepository.findByEmail(principal.getName()).orElseThrow();
        user.setXpGoal(goal);
        userRepository.save(user);
        return Map.of("xpGoal", user.getXpGoal());
    }

    // Set profile avatar emoji
    @PutMapping("/avatar")
    public Map<String, Object> setAvatar(@RequestBody Map<String, String> body, Principal principal) {
        String avatar = body.getOrDefault("avatar", "😀");
        User user = userRepository.findByEmail(principal.getName()).orElseThrow();
        user.setAvatar(avatar);
        userRepository.save(user);
        return Map.of("avatar", user.getAvatar());
    }

    // Buy a streak freeze with gems 🔒
    @PostMapping("/streak-freeze")
    public Map<String, Object> buyStreakFreeze(Principal principal) {
        User user = userRepository.findByEmail(principal.getName()).orElseThrow();

        if (user.getGems() < STREAK_FREEZE_COST) {
            return Map.of(
                    "success", false,
                    "message", "Not enough gems — need " + STREAK_FREEZE_COST,
                    "gems", user.getGems(),
                    "streakFreezes", user.getStreakFreezes()
            );
        }

        user.setGems(user.getGems() - STREAK_FREEZE_COST);
        user.setStreakFreezes(user.getStreakFreezes() + 1);
        userRepository.save(user);

        return Map.of(
                "success", true,
                "message", "Streak freeze bought! 🔒",
                "gems", user.getGems(),
                "streakFreezes", user.getStreakFreezes()
        );
    }
}
