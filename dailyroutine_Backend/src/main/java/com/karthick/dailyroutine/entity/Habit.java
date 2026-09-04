package com.karthick.dailyroutine.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDate;
import java.util.HashSet;
import java.util.Set;

@Entity
@Getter
@Setter
@Table(name = "habits")
public class Habit {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;
    private String icon = "⭐";

    @ManyToOne
    @JoinColumn(name = "user_id")
    @JsonIgnore
    private User user;

    @ElementCollection
    @CollectionTable(name = "habit_check_ins", joinColumns = @JoinColumn(name = "habit_id"))
    private Set<LocalDate> checkIns = new HashSet<>();

    public boolean isCompletedToday() {
        return checkIns.contains(LocalDate.now());
    }
}
