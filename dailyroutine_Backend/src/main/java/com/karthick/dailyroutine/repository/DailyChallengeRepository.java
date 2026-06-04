package com.karthick.dailyroutine.repository;

import com.karthick.dailyroutine.entity.DailyChallenge;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DailyChallengeRepository extends JpaRepository<DailyChallenge, Long> {
}
