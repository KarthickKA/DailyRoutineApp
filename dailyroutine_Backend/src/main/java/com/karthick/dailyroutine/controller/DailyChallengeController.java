package com.karthick.dailyroutine.controller;

import com.karthick.dailyroutine.entity.DailyChallenge;
import com.karthick.dailyroutine.entity.Streak;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.entity.UserDailyChallenge;
import com.karthick.dailyroutine.repository.UserRepository;
import com.karthick.dailyroutine.service.DailyChallengeService;
import com.karthick.dailyroutine.service.StreakService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.Map;

@RestController
@RequestMapping("/api/challenges")
public class DailyChallengeController {

    @Autowired
    private DailyChallengeService challengeService;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private StreakService streakService;

    @PostMapping
    public DailyChallenge createChallenge(@RequestBody DailyChallenge challenge) {
        return challengeService.createChallenge(challenge);
    }

    // ✅ Now uses logged-in user
    @GetMapping("/today")
    public UserDailyChallenge getTodayChallenge(Principal principal) {
        User user = userRepository.findByEmail(principal.getName()).orElseThrow();
        return challengeService.assignDailyChallenge(user);
    }

    // ✅ New — complete today's challenge + update streak
    @PutMapping("/{id}/complete")
    public Map<String, Object> completeChallenge(
            @PathVariable Long id,
            Principal principal
    ) {
        User user = userRepository.findByEmail(principal.getName()).orElseThrow();
        challengeService.markComplete(id);
        Streak streak = streakService.updateStreak(user.getId()); // 👈 updates streak on complete

        return Map.of(
                "message", "Challenge completed!",
                "currentStreak", streak.getCurrentStreak(),
                "longestStreak", streak.getLongestStreak()
        );
    }
}
