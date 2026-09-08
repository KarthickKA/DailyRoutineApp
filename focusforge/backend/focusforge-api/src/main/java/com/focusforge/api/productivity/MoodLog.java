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
@Table(name = "ff_mood_logs")
public class MoodLog {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    private User user;

    @Column(nullable = false)
    private Instant loggedAt = Instant.now();

    @Column(nullable = false)
    private int moodScore;

    private Integer energyScore;
    private Integer stressScore;
    private Integer sleepQuality;

    @Column(columnDefinition = "TEXT")
    private String tags;

    @Column(columnDefinition = "TEXT")
    private String note;

    protected MoodLog() {
    }

    public static MoodLog create(User user, int mood, Integer energy, Integer stress, Integer sleep, String tags, String note) {
        MoodLog log = new MoodLog();
        log.user = user;
        log.moodScore = mood;
        log.energyScore = energy;
        log.stressScore = stress;
        log.sleepQuality = sleep;
        log.tags = tags;
        log.note = note;
        return log;
    }

    public UUID getId() {
        return id;
    }

    public Instant getLoggedAt() {
        return loggedAt;
    }

    public int getMoodScore() {
        return moodScore;
    }

    public Integer getEnergyScore() {
        return energyScore;
    }

    public Integer getStressScore() {
        return stressScore;
    }

    public Integer getSleepQuality() {
        return sleepQuality;
    }
}

