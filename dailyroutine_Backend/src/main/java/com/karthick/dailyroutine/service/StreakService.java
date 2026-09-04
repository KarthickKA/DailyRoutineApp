package com.karthick.dailyroutine.service;

import com.karthick.dailyroutine.entity.Streak;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.repository.StreakRepository;
import com.karthick.dailyroutine.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDate;

@Service
public class StreakService {
    @Autowired
    private StreakRepository streakRepository;

    @Autowired
    private UserRepository userRepository;

    public Streak updateStreak(Long userId){
        User user = userRepository.findById(userId).orElseThrow(() -> new RuntimeException("User not found"));
        Streak streak = streakRepository.findByUserId(userId).orElse(new Streak());

        streak.setUser(user);

        LocalDate today = LocalDate.now();
        LocalDate last = streak.getLastCompletedDate();

        if (last == null) {
            streak.setCurrentStreak(1);
        } else if (last.equals(today)) {
            // already completed today — no change
        } else if (last.plusDays(1).equals(today)) {
            streak.setCurrentStreak(streak.getCurrentStreak() + 1);
        } else {
            // missed one or more days
            if (user.getStreakFreezes() > 0) {
                // streak freeze saves the day 🔥🔒
                user.setStreakFreezes(user.getStreakFreezes() - 1);
                userRepository.save(user);
                streak.setFreezeUsed(true);
            } else {
                streak.setCurrentStreak(1);
            }
        }

        if (streak.getCurrentStreak() > streak.getLongestStreak()) {
            streak.setLongestStreak(streak.getCurrentStreak());
        }
        streak.setLastCompletedDate(today);
        return streakRepository.save(streak);
    }

    public Streak getStreak(Long userId){
        return streakRepository.findByUserId(userId).orElse(null);
    }
}
