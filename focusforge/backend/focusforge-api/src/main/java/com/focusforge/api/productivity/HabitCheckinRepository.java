package com.focusforge.api.productivity;

import com.focusforge.api.user.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.Optional;
import java.util.UUID;

public interface HabitCheckinRepository extends JpaRepository<HabitCheckin, UUID> {
    Optional<HabitCheckin> findByHabitAndCheckinDate(Habit habit, LocalDate checkinDate);

    long countByUserAndCheckinDateAndCompletedTrue(User user, LocalDate checkinDate);
}

