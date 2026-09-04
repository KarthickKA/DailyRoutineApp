package com.karthick.dailyroutine.entity;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.persistence.*;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Getter;
import lombok.Setter;

@Entity
@Getter
@Setter
@Table(name = "users")
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @NotBlank
    @Size(max = 100)
    private String name;

    @Column(unique = true)
    @NotBlank
    @Email
    @Size(max = 254)
    private String email;

    @JsonProperty(access = JsonProperty.Access.WRITE_ONLY)
    @NotBlank
    @Size(min = 1, max = 128)
    private String password;

    private Integer xp = 0;

    private Integer gems;

    private Integer xpGoal;

    private Integer streakFreezes;

    @Size(max = 10)
    private String avatar;

    public int getXp() {
        return xp == null ? 0 : xp;
    }

    public void setXp(int xp) {
        this.xp = xp;
    }

    public int getGems() {
        return gems == null ? 0 : gems;
    }

    public void setGems(int gems) {
        this.gems = gems;
    }

    public int getXpGoal() {
        return xpGoal == null ? 20 : xpGoal;
    }

    public void setXpGoal(int xpGoal) {
        this.xpGoal = xpGoal;
    }

    public int getStreakFreezes() {
        return streakFreezes == null ? 0 : streakFreezes;
    }

    public void setStreakFreezes(int streakFreezes) {
        this.streakFreezes = streakFreezes;
    }

    public String getAvatar() {
        return (avatar == null || avatar.isBlank()) ? "😀" : avatar;
    }

    public void setAvatar(String avatar) {
        this.avatar = avatar;
    }

    public int getLevel() {
        return getXp() / 100 + 1;
    }
}
