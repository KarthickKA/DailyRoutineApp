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
import java.time.LocalDate;
import java.util.UUID;

@Entity
@Table(name = "ff_tasks")
public class TaskItem {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY)
    private Goal goal;

    @Column(nullable = false, length = 180)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(nullable = false, length = 40)
    private String status = "TODO";

    private LocalDate dueDate;

    private Integer estimatedMinutes;

    @Column(nullable = false, length = 40)
    private String source = "MANUAL";

    @Column(nullable = false)
    private int priority = 3;

    private Instant completedAt;

    @Column(nullable = false)
    private Instant createdAt;

    @Column(nullable = false)
    private Instant updatedAt;

    protected TaskItem() {
    }

    public static TaskItem create(User user, Goal goal, String title, String description,
                                  LocalDate dueDate, Integer estimatedMinutes, String source, int priority) {
        TaskItem task = new TaskItem();
        task.user = user;
        task.goal = goal;
        task.title = title;
        task.description = description;
        task.dueDate = dueDate;
        task.estimatedMinutes = estimatedMinutes;
        task.source = source == null || source.isBlank() ? "MANUAL" : source;
        task.priority = priority;
        return task;
    }

    public void complete() {
        this.status = "DONE";
        this.completedAt = Instant.now();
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

    public String getDescription() {
        return description;
    }

    public String getStatus() {
        return status;
    }

    public LocalDate getDueDate() {
        return dueDate;
    }

    public Integer getEstimatedMinutes() {
        return estimatedMinutes;
    }

    public String getSource() {
        return source;
    }

    public int getPriority() {
        return priority;
    }

    public Instant getCompletedAt() {
        return completedAt;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }
}
