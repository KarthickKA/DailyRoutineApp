package com.focusforge.api.productivity;

import com.focusforge.api.user.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;

import java.time.Instant;
import java.time.LocalTime;
import java.util.UUID;

@Entity
@Table(name = "ff_habits")
public class Habit {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY)
    private Goal goal;

    @Column(nullable = false, length = 160)
    private String title;

    @Column(length = 80)
    private String category;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String frequencyRule = "{\"type\":\"daily\"}";

    private LocalTime reminderTime;

    @Column(nullable = false)
    private int difficulty = 2;

    @Column(nullable = false)
    private boolean active = true;

    @Column(nullable = false)
    private Instant createdAt;

    @Column(nullable = false)
    private Instant updatedAt;

    protected Habit() {
    }

    public static Habit create(User user, Goal goal, String title, String category, String frequencyRule, LocalTime reminderTime) {
        Habit habit = new Habit();
        habit.user = user;
        habit.goal = goal;
        habit.title = title;
        habit.category = category;
        habit.frequencyRule = frequencyRule == null || frequencyRule.isBlank() ? "{\"type\":\"daily\"}" : frequencyRule;
        habit.reminderTime = reminderTime;
        return habit;
    }

    @PrePersist
    void onCreate() {
        Instant now = Instant.now();
        createdAt = now;
        updatedAt = now;
    }

    @PreUpdate
    void onUpdate() {
        updatedAt = Instant.now();
    }

    public UUID getId() {
        return id;
    }

    public User getUser() {
        return user;
    }

    public Goal getGoal() {
        return goal;
    }

    public String getTitle() {
        return title;
    }

    public String getCategory() {
        return category;
    }

    public String getFrequencyRule() {
        return frequencyRule;
    }

    public LocalTime getReminderTime() {
        return reminderTime;
    }

    public int getDifficulty() {
        return difficulty;
    }

    public boolean isActive() {
        return active;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }
}

