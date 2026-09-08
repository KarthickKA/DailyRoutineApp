package com.focusforge.api.productivity;

import com.focusforge.api.user.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface GoalRepository extends JpaRepository<Goal, UUID> {
    List<Goal> findByUserOrderByCreatedAtDesc(User user);

    List<Goal> findTop5ByUserAndStatusOrderByCreatedAtDesc(User user, String status);

    Optional<Goal> findByIdAndUser(UUID id, User user);
}

