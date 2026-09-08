package com.focusforge.api.productivity;

import com.focusforge.api.user.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

public interface MoodLogRepository extends JpaRepository<MoodLog, UUID> {
    List<MoodLog> findTop14ByUserOrderByLoggedAtDesc(User user);
}

