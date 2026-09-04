package com.karthick.dailyroutine.entity;


import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Table(name = "daily_challenges")
public class DailyChallenge {
    private String title;
    private String description;
    private String difficulty;
    private int xpReward;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    public DailyChallenge(String title, String description, String difficulty, int xpReward) {
        this.title = title;
        this.description = description;
        this.difficulty = difficulty;
        this.xpReward = xpReward;
    }
}
