package com.focusforge.api.productivity;

import com.focusforge.api.user.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface HabitRepository extends JpaRepository<Habit, UUID> {
    List<Habit> findByUserAndActiveTrueOrderByCreatedAtDesc(User user);

    Optional<Habit> findByIdAndUser(UUID id, User user);
}

