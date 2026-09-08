package com.focusforge.api.productivity;

import com.focusforge.api.user.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "ff_focus_sessions")
public class FocusSession {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY)
    private TaskItem task;

    @ManyToOne(fetch = FetchType.LAZY)
    private Goal goal;

    @Column(nullable = false, length = 40)
    private String mode = "POMODORO";

    @Column(nullable = false)
    private int plannedMinutes;

    private Integer actualMinutes;

    @Column(nullable = false)
    private Instant startedAt;

    private Instant endedAt;

    @Column(nullable = false)
    private boolean completed;

    @Column(nullable = false)
    private int distractionCount;

    @Column(columnDefinition = "TEXT")
    private String note;

    protected FocusSession() {
    }

    public static FocusSession start(User user, TaskItem task, Goal goal, String mode, int plannedMinutes) {
        FocusSession session = new FocusSession();
        session.user = user;
        session.task = task;
        session.goal = goal;
        session.mode = mode == null ? "POMODORO" : mode;
        session.plannedMinutes = plannedMinutes;
        session.startedAt = Instant.now();
        return session;
    }

    public void complete(int actualMinutes, boolean completed, int distractionCount, String note) {
        this.actualMinutes = actualMinutes;
        this.completed = completed;
        this.distractionCount = distractionCount;
        this.note = note;
        this.endedAt = Instant.now();
    }

    public UUID getId() {
        return id;
    }

    public TaskItem getTask() {
        return task;
    }

    public Goal getGoal() {
        return goal;
    }

    public String getMode() {
        return mode;
    }

    public int getPlannedMinutes() {
        return plannedMinutes;
    }

    public Integer getActualMinutes() {
        return actualMinutes;
    }

    public Instant getStartedAt() {
        return startedAt;
    }

    public Instant getEndedAt() {
        return endedAt;
    }

    public boolean isCompleted() {
        return completed;
    }

    public int getDistractionCount() {
        return distractionCount;
    }
}

