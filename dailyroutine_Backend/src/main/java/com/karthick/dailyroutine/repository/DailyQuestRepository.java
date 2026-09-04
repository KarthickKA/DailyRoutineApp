package com.karthick.dailyroutine.repository;

import com.karthick.dailyroutine.entity.DailyQuest;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface DailyQuestRepository extends JpaRepository<DailyQuest, Long> {

    Optional<DailyQuest> findByUserIdAndTypeAndQuestDate(Long userId, String type, LocalDate questDate);

    List<DailyQuest> findByUserIdAndQuestDate(Long userId, LocalDate questDate);
}
