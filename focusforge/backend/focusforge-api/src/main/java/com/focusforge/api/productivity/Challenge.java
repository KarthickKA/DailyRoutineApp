package com.focusforge.api.productivity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

@Entity
@Table(name = "ff_challenges")
public class Challenge {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false, length = 180)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(nullable = false, length = 40)
    private String visibility = "PUBLIC";

    @Column(length = 80)
    private String category;

    @Column(nullable = false)
    private LocalDate startsOn;

    @Column(nullable = false)
    private LocalDate endsOn;

    @Column(nullable = false)
    private int rewardXp;

    @Column(nullable = false)
    private boolean active = true;

    @Column(nullable = false)
    private Instant createdAt = Instant.now();

    protected Challenge() {
    }

    public static Challenge publicChallenge(String title, String description, String category,
                                            LocalDate startsOn, LocalDate endsOn, int rewardXp) {
        Challenge challenge = new Challenge();
        challenge.title = title;
        challenge.description = description;
        challenge.category = category;
        challenge.startsOn = startsOn;
        challenge.endsOn = endsOn;
        challenge.rewardXp = rewardXp;
        return challenge;
    }

    public UUID getId() {
        return id;
    }

    public String getTitle() {
        return title;
    }

    public String getDescription() {
        return description;
    }

    public String getVisibility() {
        return visibility;
    }

    public String getCategory() {
        return category;
    }

    public LocalDate getStartsOn() {
        return startsOn;
    }

    public LocalDate getEndsOn() {
        return endsOn;
    }

    public int getRewardXp() {
        return rewardXp;
    }
}

