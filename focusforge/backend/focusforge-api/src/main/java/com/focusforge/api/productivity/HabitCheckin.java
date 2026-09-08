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
import java.time.LocalDate;
import java.util.UUID;

@Entity
@Table(name = "ff_habit_checkins")
public class HabitCheckin {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    private Habit habit;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    private User user;

    @Column(nullable = false)
    private LocalDate checkinDate;

    @Column(nullable = false)
    private boolean completed;

    @Column(nullable = false)
    private boolean skipped;

    @Column(columnDefinition = "TEXT")
    private String note;

    @Column(nullable = false)
    private Instant createdAt = Instant.now();

    protected HabitCheckin() {
    }

    public static HabitCheckin create(User user, Habit habit, LocalDate checkinDate, boolean completed, boolean skipped, String note) {
        HabitCheckin checkin = new HabitCheckin();
        checkin.user = user;
        checkin.habit = habit;
        checkin.checkinDate = checkinDate;
        checkin.completed = completed;
        checkin.skipped = skipped;
        checkin.note = note;
        return checkin;
    }

    public UUID getId() {
        return id;
    }

    public LocalDate getCheckinDate() {
        return checkinDate;
    }

    public boolean isCompleted() {
        return completed;
    }
}

