package com.karthick.dailyroutine.controller;

import com.karthick.dailyroutine.entity.Streak;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.entity.UserDailyChallenge;
import com.karthick.dailyroutine.repository.UserRepository;
import com.karthick.dailyroutine.service.DailyChallengeService;
import com.karthick.dailyroutine.service.StreakService;
import com.karthick.dailyroutine.service.XpService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.Map;

@RestController
@RequestMapping("/api/challenges")
public class DailyChallengeController {

    public static final int XP_PER_CHALLENGE = 20;

    @Autowired
    private DailyChallengeService challengeService;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private StreakService streakService;

    @Autowired
    private XpService xpService;

    private User getUser(Principal principal) {
        return userRepository.findByEmail(principal.getName())
                .orElseThrow(() -> new RuntimeException("User not found"));
    }

    @PostMapping
    public ResponseEntity<?> createChallenge(@RequestBody com.karthick.dailyroutine.entity.DailyChallenge challenge) {
        return ResponseEntity.status(403).body(Map.of("error", "Admin access required"));
    }

    @GetMapping("/today")
    public UserDailyChallenge getTodayChallenge(Principal principal) {
        User user = getUser(principal);
        return challengeService.assignDailyChallenge(user);
    }

    @PutMapping("/{id}/complete")
    public ResponseEntity<?> completeChallenge(
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, String> body,
            Principal principal
    ) {
        User user = getUser(principal);

        UserDailyChallenge userChallenge = challengeService.getById(id);

        if (!userChallenge.getUser().getId().equals(user.getId())) {
            return ResponseEntity.status(403)
                    .body(Map.of("error", "Access denied"));
        }

        boolean alreadyDone = Boolean.TRUE.equals(userChallenge.getCompleted());

        if (body != null && body.get("reflection") != null
                && !body.get("reflection").isBlank()) {
            userChallenge.setReflection(body.get("reflection").trim());
        }

        challengeService.markComplete(id);
        Streak streak = streakService.updateStreak(user.getId());

        if (!alreadyDone) {
            xpService.award(user, XP_PER_CHALLENGE, "CHALLENGE");
        }

        return ResponseEntity.ok(Map.of(
                "message", "Challenge completed!",
                "currentStreak", streak.getCurrentStreak(),
                "longestStreak", streak.getLongestStreak(),
                "freezeUsed", streak.isFreezeUsed(),
                "xp", user.getXp(),
                "level", user.getLevel(),
                "gems", user.getGems()
        ));
    }
}
