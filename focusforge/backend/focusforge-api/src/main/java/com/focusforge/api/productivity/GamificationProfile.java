package com.focusforge.api.productivity;

import com.focusforge.api.user.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "ff_gamification_profiles")
public class GamificationProfile {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    private User user;

    @Column(nullable = false)
    private int xp;

    @Column(nullable = false)
    private int level = 1;

    @Column(nullable = false)
    private int currentStreak;

    @Column(nullable = false)
    private int bestStreak;

    @Column(nullable = false)
    private int streakFreezes;

    @Column(nullable = false)
    private Instant updatedAt = Instant.now();

    protected GamificationProfile() {
    }

    public static GamificationProfile forUser(User user) {
        GamificationProfile profile = new GamificationProfile();
        profile.user = user;
        return profile;
    }

    public void award(int points) {
        xp += Math.max(points, 0);
        level = Math.max(1, (xp / 1000) + 1);
        updatedAt = Instant.now();
    }

    public int getXp() {
        return xp;
    }

    public int getLevel() {
        return level;
    }

    public int getCurrentStreak() {
        return currentStreak;
    }

    public int getBestStreak() {
        return bestStreak;
    }

    public int getStreakFreezes() {
        return streakFreezes;
    }
}

