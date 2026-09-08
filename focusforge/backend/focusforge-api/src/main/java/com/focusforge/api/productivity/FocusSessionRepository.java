package com.focusforge.api.productivity;

import com.focusforge.api.user.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public interface FocusSessionRepository extends JpaRepository<FocusSession, UUID> {
    Optional<FocusSession> findByIdAndUser(UUID id, User user);

    @Query("select coalesce(sum(f.actualMinutes), 0) from FocusSession f where f.user = :user and f.completed = true and f.startedAt >= :from")
    long sumCompletedMinutesSince(@Param("user") User user, @Param("from") Instant from);
}

