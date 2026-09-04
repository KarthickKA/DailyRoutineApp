package com.karthick.dailyroutine.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Getter
@Setter
@Table(name = "xp_log", indexes = {
        @Index(name = "idx_xp_user_date", columnList = "user_id, log_date")
})
public class XpLog {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "user_id")
    @JsonIgnore
    private User user;

    private int amount;

    private String source;

    private LocalDate logDate;

    private LocalDateTime createdAt;
}
