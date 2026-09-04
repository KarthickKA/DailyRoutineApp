package com.karthick.dailyroutine.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDate;

@Entity
@Getter
@Setter
@Table(name = "daily_quests", uniqueConstraints = {
        @UniqueConstraint(name = "uq_quest_user_type_date",
                columnNames = {"user_id", "quest_type", "quest_date"})
})
public class DailyQuest {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "user_id")
    @JsonIgnore
    private User user;

    @Column(name = "quest_type")
    private String type;

    private String title;

    private String description;

    private int target;

    private int rewardXp;

    private int rewardGems;

    @Column(name = "quest_date")
    private LocalDate questDate;

    private boolean claimed;
}
