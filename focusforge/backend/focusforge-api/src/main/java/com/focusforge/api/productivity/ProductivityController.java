package com.focusforge.api.productivity;

import com.focusforge.api.user.User;
import jakarta.validation.Valid;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static com.focusforge.api.productivity.ProductivityDtos.*;

@RestController
@RequestMapping
public class ProductivityController {
    private final ProductivityService service;

    public ProductivityController(ProductivityService service) {
        this.service = service;
    }

    @PostMapping("/onboarding/complete")
    TodayDashboard completeOnboarding(@AuthenticationPrincipal User user, @Valid @RequestBody OnboardingRequest request) {
        return service.completeOnboarding(user, request);
    }

    @GetMapping("/today")
    TodayDashboard today(@AuthenticationPrincipal User user) {
        return service.dashboard(user);
    }

    @GetMapping("/goals")
    List<GoalResponse> goals(@AuthenticationPrincipal User user) {
        return service.listGoals(user);
    }

    @PostMapping("/goals")
    @ResponseStatus(HttpStatus.CREATED)
    GoalResponse createGoal(@AuthenticationPrincipal User user, @Valid @RequestBody CreateGoalRequest request) {
        return service.createGoal(user, request);
    }

    @GetMapping("/habits")
    List<HabitResponse> habits(@AuthenticationPrincipal User user) {
        return service.listHabits(user);
    }

    @PostMapping("/habits")
    @ResponseStatus(HttpStatus.CREATED)
    HabitResponse createHabit(@AuthenticationPrincipal User user, @Valid @RequestBody CreateHabitRequest request) {
        return service.createHabit(user, request);
    }

    @PostMapping("/habits/{habitId}/checkins")
    HabitResponse checkinHabit(@AuthenticationPrincipal User user,
                               @PathVariable UUID habitId,
                               @Valid @RequestBody HabitCheckinRequest request) {
        return service.checkinHabit(user, habitId, request);
    }

    @GetMapping("/tasks")
    List<TaskResponse> tasks(@AuthenticationPrincipal User user,
                             @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        return service.listTasks(user, date);
    }

    @PostMapping("/tasks")
    @ResponseStatus(HttpStatus.CREATED)
    TaskResponse createTask(@AuthenticationPrincipal User user, @Valid @RequestBody CreateTaskRequest request) {
        return service.createTask(user, request);
    }

    @PostMapping("/tasks/{taskId}/complete")
    TaskResponse completeTask(@AuthenticationPrincipal User user, @PathVariable UUID taskId) {
        return service.completeTask(user, taskId);
    }

    @PostMapping("/focus-sessions")
    @ResponseStatus(HttpStatus.CREATED)
    FocusSessionResponse startFocus(@AuthenticationPrincipal User user, @Valid @RequestBody StartFocusSessionRequest request) {
        return service.startFocus(user, request);
    }

    @PostMapping("/focus-sessions/{sessionId}/complete")
    FocusSessionResponse completeFocus(@AuthenticationPrincipal User user,
                                       @PathVariable UUID sessionId,
                                       @Valid @RequestBody CompleteFocusSessionRequest request) {
        return service.completeFocus(user, sessionId, request);
    }

    @GetMapping("/journal/entries")
    List<JournalEntryResponse> journals(@AuthenticationPrincipal User user) {
        return service.listJournals(user);
    }

    @PostMapping("/journal/entries")
    JournalEntryResponse saveJournal(@AuthenticationPrincipal User user, @Valid @RequestBody JournalEntryRequest request) {
        return service.saveJournal(user, request);
    }

    @PostMapping("/mood-logs")
    @ResponseStatus(HttpStatus.CREATED)
    MoodLogResponse logMood(@AuthenticationPrincipal User user, @Valid @RequestBody MoodLogRequest request) {
        return service.logMood(user, request);
    }

    @GetMapping("/learning/skills")
    List<SkillResponse> skills(@AuthenticationPrincipal User user) {
        return service.listSkills(user);
    }

    @PostMapping("/learning/skills")
    @ResponseStatus(HttpStatus.CREATED)
    SkillResponse createSkill(@AuthenticationPrincipal User user, @Valid @RequestBody CreateSkillRequest request) {
        return service.createSkill(user, request);
    }

    @GetMapping("/challenges")
    List<ChallengeResponse> challenges() {
        return service.listChallenges();
    }

    @PostMapping("/challenges/{challengeId}/join")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void joinChallenge(@AuthenticationPrincipal User user, @PathVariable UUID challengeId) {
        service.joinChallenge(user, challengeId);
    }

    @GetMapping("/gamification/me")
    GamificationResponse gamification(@AuthenticationPrincipal User user) {
        return service.gamification(user);
    }

    @GetMapping("/analytics/me/weekly")
    Map<String, Object> analytics(@AuthenticationPrincipal User user) {
        return service.weeklyAnalytics(user);
    }

    @PostMapping("/ai/daily-tasks/generate")
    List<TaskResponse> generateDailyTasks(@AuthenticationPrincipal User user,
                                          @RequestBody(required = false) GenerateDailyTasksRequest request) {
        return service.generateDailyTasks(user, request == null ? new GenerateDailyTasksRequest(null, null, true) : request);
    }

    @PostMapping("/ai/coach/messages")
    CoachMessageResponse coach(@AuthenticationPrincipal User user, @Valid @RequestBody CoachMessageRequest request) {
        return service.coach(user, request);
    }

    @GetMapping("/notifications/preferences")
    Map<String, Object> notificationPreferences() {
        return Map.of(
                "pushEnabled", true,
                "dailyPlan", true,
                "habitReminders", true,
                "weeklyReport", true
        );
    }

    @PutMapping("/notifications/preferences")
    Map<String, Object> updateNotificationPreferences(@RequestBody Map<String, Object> request) {
        return request;
    }

    @GetMapping("/billing/subscription")
    Map<String, Object> subscription() {
        return Map.of(
                "plan", "FREE",
                "status", "ACTIVE",
                "aiMonthlyQuota", 30,
                "upgradeUrl", "https://focusforge.app/checkout"
        );
    }

    @PatchMapping("/billing/subscription")
    Map<String, Object> changeSubscription(@RequestBody Map<String, Object> request) {
        return Map.of(
                "status", "CHECKOUT_REQUIRED",
                "checkoutUrl", "https://focusforge.app/checkout?plan=" + request.getOrDefault("plan", "pro")
        );
    }
}

