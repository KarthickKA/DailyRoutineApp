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
@Table(name = "ff_learning_skills")
public class LearningSkill {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY)
    private Goal goal;

    @Column(nullable = false, length = 160)
    private String name;

    @Column(length = 80)
    private String targetLevel;

    private Integer confidenceScore;

    @Column(nullable = false)
    private Instant createdAt = Instant.now();

    protected LearningSkill() {
    }

    public static LearningSkill create(User user, Goal goal, String name, String targetLevel, Integer confidenceScore) {
        LearningSkill skill = new LearningSkill();
        skill.user = user;
        skill.goal = goal;
        skill.name = name;
        skill.targetLevel = targetLevel;
        skill.confidenceScore = confidenceScore;
        return skill;
    }

    public UUID getId() {
        return id;
    }

    public Goal getGoal() {
        return goal;
    }

    public String getName() {
        return name;
    }

    public String getTargetLevel() {
        return targetLevel;
    }

    public Integer getConfidenceScore() {
        return confidenceScore;
    }
}

