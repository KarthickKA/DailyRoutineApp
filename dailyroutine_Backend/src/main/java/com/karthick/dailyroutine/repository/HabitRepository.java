package com.karthick.dailyroutine.repository;

import com.karthick.dailyroutine.entity.Habit;
import com.karthick.dailyroutine.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface HabitRepository extends JpaRepository<Habit, Long> {
    List<Habit> findByUser(User user);
    long countByUser(User user);
}
