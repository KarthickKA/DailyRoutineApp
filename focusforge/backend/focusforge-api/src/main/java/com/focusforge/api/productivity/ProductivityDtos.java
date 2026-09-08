package com.focusforge.api.productivity;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public final class ProductivityDtos {
    private ProductivityDtos() {
    }

    public record OnboardingRequest(
            @NotBlank String persona,
            List<String> goals,
            String focusStyle,
            String coachTone,
            LocalTime dailyPlanningTime
    ) {
    }

    public record TodayDashboard(
            LocalDate date,
            TaskResponse aiTopTask,
            List<HabitResponse> habits,
            List<GoalResponse> goals,
            List<TaskResponse> tasks,
            Map<String, Object> metrics,
            GamificationResponse gamification
    ) {
    }

    public record CreateGoalRequest(
            @NotBlank String title,
            String description,
            String category,
            LocalDate targetDate,
            Boolean generateMilestones
    ) {
    }

    public record GoalResponse(
            UUID id,
            String title,
            String description,
            String category,
            String status,
            LocalDate targetDate,
            double progressPercent
    ) {
    }

    public record CreateHabitRequest(
            @NotBlank String title,
            String category,
            UUID goalId,
            String frequencyRule,
            LocalTime reminderTime
    ) {
    }

    public record HabitResponse(
            UUID id,
            String title,
            String category,
            UUID goalId,
            String frequencyRule,
            LocalTime reminderTime,
            boolean active,
            boolean checkedInToday
    ) {
    }

    public record HabitCheckinRequest(
            @NotNull LocalDate checkinDate,
            Boolean completed,
            Boolean skipped,
            String note
    ) {
    }

    public record CreateTaskRequest(
            @NotBlank String title,
            String description,
            UUID goalId,
            LocalDate dueDate,
            Integer estimatedMinutes,
            Integer priority
    ) {
    }

    public record TaskResponse(
            UUID id,
            String title,
            String description,
            String status,
            LocalDate dueDate,
            Integer estimatedMinutes,
            String source,
            int priority,
            UUID goalId
    ) {
    }

    public record StartFocusSessionRequest(
            UUID taskId,
            UUID goalId,
            String mode,
            @Min(1) int plannedMinutes
    ) {
    }

    public record CompleteFocusSessionRequest(
            @Min(1) int actualMinutes,
            boolean completed,
            @Min(0) int distractionCount,
            String note
    ) {
    }

    public record FocusSessionResponse(
            UUID id,
            UUID taskId,
            UUID goalId,
            String mode,
            int plannedMinutes,
            Integer actualMinutes,
            Instant startedAt,
            Instant endedAt,
            boolean completed,
            int distractionCount
    ) {
    }

    public record JournalEntryRequest(
            @NotNull LocalDate entryDate,
            String title,
            @NotBlank String body,
            List<String> tags,
            Boolean aiProcessingAllowed
    ) {
    }

    public record JournalEntryResponse(
            UUID id,
            LocalDate entryDate,
            String title,
            String body,
            List<String> tags,
            boolean aiProcessingAllowed
    ) {
    }

    public record MoodLogRequest(
            @Min(1) @Max(5) int moodScore,
            @Min(1) @Max(5) Integer energyScore,
            @Min(1) @Max(5) Integer stressScore,
            @Min(1) @Max(5) Integer sleepQuality,
            List<String> tags,
            String note
    ) {
    }

    public record MoodLogResponse(
            UUID id,
            Instant loggedAt,
            int moodScore,
            Integer energyScore,
            Integer stressScore,
            Integer sleepQuality
    ) {
    }

    public record CreateSkillRequest(
            @NotBlank String name,
            UUID goalId,
            String targetLevel,
            @Min(1) @Max(5) Integer confidenceScore
    ) {
    }

    public record SkillResponse(
            UUID id,
            UUID goalId,
            String name,
            String targetLevel,
            Integer confidenceScore
    ) {
    }

    public record ChallengeResponse(
            UUID id,
            String title,
            String description,
            String visibility,
            String category,
            LocalDate startsOn,
            LocalDate endsOn,
            int rewardXp
    ) {
    }

    public record GamificationResponse(
            int xp,
            int level,
            int currentStreak,
            int bestStreak,
            int streakFreezes
    ) {
    }

    public record GenerateDailyTasksRequest(
            LocalDate date,
            Integer availableMinutes,
            Boolean includeMoodContext
    ) {
    }

    public record CoachMessageRequest(@NotBlank String message) {
    }

    public record CoachMessageResponse(String message, List<String> suggestions) {
    }
}

