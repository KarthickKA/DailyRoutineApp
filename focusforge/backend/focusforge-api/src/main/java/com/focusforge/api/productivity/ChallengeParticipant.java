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
@Table(name = "ff_challenge_participants")
public class ChallengeParticipant {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    private Challenge challenge;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    private User user;

    @Column(nullable = false)
    private Instant joinedAt = Instant.now();

    @Column(nullable = false)
    private int completedDays;

    protected ChallengeParticipant() {
    }

    public static ChallengeParticipant join(User user, Challenge challenge) {
        ChallengeParticipant participant = new ChallengeParticipant();
        participant.user = user;
        participant.challenge = challenge;
        return participant;
    }
}

