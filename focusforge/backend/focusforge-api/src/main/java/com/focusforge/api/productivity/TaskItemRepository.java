package com.focusforge.api.productivity;

import com.focusforge.api.user.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface TaskItemRepository extends JpaRepository<TaskItem, UUID> {
    List<TaskItem> findByUserAndDueDateOrderByPriorityAscCreatedAtDesc(User user, LocalDate dueDate);

    List<TaskItem> findByUserOrderByCreatedAtDesc(User user);

    Optional<TaskItem> findByIdAndUser(UUID id, User user);

    long countByUserAndDueDateAndStatus(User user, LocalDate dueDate, String status);
}

