package com.karthick.dailyroutine.repository;

import com.karthick.dailyroutine.entity.UserDailyChallenge;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.Optional;

public interface UserDailyChallengeRepository
        extends JpaRepository<UserDailyChallenge, Long> {

    Optional<UserDailyChallenge>
    findByUserIdAndAssignedDate(
            Long userId,
            LocalDate assignedDate
    );
}