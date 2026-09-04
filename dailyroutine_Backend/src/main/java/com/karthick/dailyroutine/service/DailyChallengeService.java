package com.karthick.dailyroutine.service;

import com.karthick.dailyroutine.entity.DailyChallenge;
import com.karthick.dailyroutine.entity.User;
import com.karthick.dailyroutine.entity.UserDailyChallenge;
import com.karthick.dailyroutine.repository.DailyChallengeRepository;
import com.karthick.dailyroutine.repository.UserDailyChallengeRepository;
import com.karthick.dailyroutine.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.List;
import java.util.Random;

@Service
public class DailyChallengeService {

    @Autowired
    private DailyChallengeRepository challengeRepository;

    @Autowired
    private UserDailyChallengeRepository userChallengeRepository;

    @Autowired
    private UserRepository userRepository;

    public DailyChallenge createChallenge(
            DailyChallenge challenge
    ) {

        return challengeRepository.save(challenge);
    }

    // Change method signature — accept User instead of hardcoding
    public UserDailyChallenge assignDailyChallenge(User user) {

        LocalDate today = LocalDate.now();

        // ❌ Remove: Long userId = 1L;
        // ❌ Remove: User user = userRepository.findById(userId)...

        UserDailyChallenge existing =
                userChallengeRepository
                        .findByUserIdAndAssignedDate(user.getId(), today)
                        .orElse(null);

        if (existing != null) return existing;

        List<DailyChallenge> challenges = challengeRepository.findAll();

        if (challenges.isEmpty()) {
            throw new RuntimeException("No challenges in DB! Add some first.");
        }

        DailyChallenge randomChallenge =
                challenges.get(new Random().nextInt(challenges.size()));

        UserDailyChallenge userChallenge = new UserDailyChallenge();
        userChallenge.setUser(user);
        userChallenge.setChallenge(randomChallenge);
        userChallenge.setAssignedDate(today);

        return userChallengeRepository.save(userChallenge);
    }
    public void markComplete(Long challengeId) {
        UserDailyChallenge challenge = userChallengeRepository
                .findById(challengeId)
                .orElseThrow();
        challenge.setCompleted(true);
        userChallengeRepository.save(challenge);
    }

    public UserDailyChallenge getById(Long challengeId) {
        return userChallengeRepository
                .findById(challengeId)
                .orElseThrow(() -> new RuntimeException("Challenge not found"));
    }
}