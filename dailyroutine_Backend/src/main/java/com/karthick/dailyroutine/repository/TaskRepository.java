package com.karthick.dailyroutine.repository;

import com.karthick.dailyroutine.entity.Task;
import com.karthick.dailyroutine.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public interface TaskRepository
        extends JpaRepository<Task, Long> {

    List<Task> findByUser(User user);

    // Honest wins: completed tasks the user actually reflected on
    List<Task> findByUserAndCompletedTrueAndCompletionNoteNotNullAndCompletedAtGreaterThanEqual(
            User user, LocalDate since);
}