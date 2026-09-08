package com.focusforge.api.productivity;

import com.focusforge.api.common.NotFoundException;
import com.focusforge.api.user.User;
import com.focusforge.api.user.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static com.focusforge.api.productivity.ProductivityDtos.*;

@Service
public class ProductivityService {
    private final UserRepository users;
    private final GoalRepository goals;
    private final HabitRepository habits;
    private final HabitCheckinRepository habitCheckins;
    private final TaskItemRepository tasks;
    private final FocusSessionRepository focusSessions;
    private final JournalEntryRepository journalEntries;
    private final MoodLogRepository moodLogs;
    private final LearningSkillRepository learningSkills;
    private final ChallengeRepository challenges;
    private final ChallengeParticipantRepository challengeParticipants;
    private final GamificationProfileRepository gamificationProfiles;

    public ProductivityService(UserRepository users,
                               GoalRepository goals,
                               HabitRepository habits,
                               HabitCheckinRepository habitCheckins,
                               TaskItemRepository tasks,
                               FocusSessionRepository focusSessions,
                               JournalEntryRepository journalEntries,
                               MoodLogRepository moodLogs,
                               LearningSkillRepository learningSkills,
                               ChallengeRepository challenges,
                               ChallengeParticipantRepository challengeParticipants,
                               GamificationProfileRepository gamificationProfiles) {
        this.users = users;
        this.goals = goals;
        this.habits = habits;
        this.habitCheckins = habitCheckins;
        this.tasks = tasks;
        this.focusSessions = focusSessions;
        this.journalEntries = journalEntries;
        this.moodLogs = moodLogs;
        this.learningSkills = learningSkills;
        this.challenges = challenges;
        this.challengeParticipants = challengeParticipants;
        this.gamificationProfiles = gamificationProfiles;
    }

    @Transactional
    public TodayDashboard completeOnboarding(User principal, OnboardingRequest request) {
        User user = managedUser(principal);
        user.setPersona(request.persona());
        if (request.coachTone() != null) {
            user.setCoachTone(request.coachTone());
        }
        if (request.focusStyle() != null) {
            user.setFocusStyle(request.focusStyle());
        }

        if (goals.findByUserOrderByCreatedAtDesc(user).isEmpty()) {
            String goalTitle = request.goals() == null || request.goals().isEmpty()
                    ? "Build a consistent focus routine"
                    : "Improve " + request.goals().get(0);
            Goal starterGoal = goals.save(Goal.create(
                    user,
                    goalTitle,
                    "Starter goal generated during onboarding.",
                    request.persona(),
                    LocalDate.now().plusDays(30)
            ));
            habits.save(Habit.create(user, starterGoal, "Plan tomorrow in 5 minutes", "planning", "{\"type\":\"daily\"}", request.dailyPlanningTime()));
            habits.save(Habit.create(user, starterGoal, "Complete one focus session", "focus", "{\"type\":\"daily\"}", null));
            habits.save(Habit.create(user, starterGoal, "Write a short reflection", "journal", "{\"type\":\"daily\"}", null));
            tasks.save(TaskItem.create(user, starterGoal, "Complete your first FocusForge session",
                    "Start with one 25-minute focus block linked to your starter goal.",
                    LocalDate.now(), 25, "AI", 1));
        }

        return dashboard(user);
    }

    @Transactional(readOnly = true)
    public TodayDashboard dashboard(User principal) {
        User user = managedUser(principal);
        LocalDate today = LocalDate.now();
        List<TaskResponse> todayTasks = tasks.findByUserAndDueDateOrderByPriorityAscCreatedAtDesc(user, today)
                .stream()
                .map(this::taskResponse)
                .toList();
        TaskResponse aiTopTask = todayTasks.stream()
                .filter(task -> "AI".equals(task.source()))
                .findFirst()
                .orElse(todayTasks.isEmpty() ? null : todayTasks.get(0));

        long habitsDone = habitCheckins.countByUserAndCheckinDateAndCompletedTrue(user, today);
        long tasksDone = tasks.countByUserAndDueDateAndStatus(user, today, "DONE");
        long focusMinutes = focusSessions.sumCompletedMinutesSince(user, today.atStartOfDay().toInstant(ZoneOffset.UTC));
        Map<String, Object> metrics = Map.of(
                "habitsCompletedToday", habitsDone,
                "tasksCompletedToday", tasksDone,
                "focusMinutesToday", focusMinutes,
                "weeklyFocusMinutes", focusSessions.sumCompletedMinutesSince(user, Instant.now().minusSeconds(7 * 24 * 60 * 60))
        );

        return new TodayDashboard(
                today,
                aiTopTask,
                habits.findByUserAndActiveTrueOrderByCreatedAtDesc(user).stream().map(habit -> habitResponse(habit, today)).toList(),
                goals.findTop5ByUserAndStatusOrderByCreatedAtDesc(user, "ACTIVE").stream().map(this::goalResponse).toList(),
                todayTasks,
                metrics,
                gamification(user)
        );
    }

    @Transactional
    public GoalResponse createGoal(User principal, CreateGoalRequest request) {
        User user = managedUser(principal);
        Goal goal = goals.save(Goal.create(user, request.title(), request.description(), request.category(), request.targetDate()));
        return goalResponse(goal);
    }

    @Transactional(readOnly = true)
    public List<GoalResponse> listGoals(User principal) {
        return goals.findByUserOrderByCreatedAtDesc(managedUser(principal)).stream().map(this::goalResponse).toList();
    }

    @Transactional
    public HabitResponse createHabit(User principal, CreateHabitRequest request) {
        User user = managedUser(principal);
        Goal goal = request.goalId() == null ? null : ownGoal(user, request.goalId());
        Habit habit = habits.save(Habit.create(user, goal, request.title(), request.category(), request.frequencyRule(), request.reminderTime()));
        return habitResponse(habit, LocalDate.now());
    }

    @Transactional(readOnly = true)
    public List<HabitResponse> listHabits(User principal) {
        User user = managedUser(principal);
        LocalDate today = LocalDate.now();
        return habits.findByUserAndActiveTrueOrderByCreatedAtDesc(user).stream().map(habit -> habitResponse(habit, today)).toList();
    }

    @Transactional
    public HabitResponse checkinHabit(User principal, UUID habitId, HabitCheckinRequest request) {
        User user = managedUser(principal);
        Habit habit = ownHabit(user, habitId);
        habitCheckins.findByHabitAndCheckinDate(habit, request.checkinDate())
                .orElseGet(() -> habitCheckins.save(HabitCheckin.create(
                        user,
                        habit,
                        request.checkinDate(),
                        request.completed() == null || request.completed(),
                        Boolean.TRUE.equals(request.skipped()),
                        request.note()
                )));
        if (request.completed() == null || request.completed()) {
            award(user, 35);
        }
        return habitResponse(habit, request.checkinDate());
    }

    @Transactional
    public TaskResponse createTask(User principal, CreateTaskRequest request) {
        User user = managedUser(principal);
        Goal goal = request.goalId() == null ? null : ownGoal(user, request.goalId());
        TaskItem task = tasks.save(TaskItem.create(
                user,
                goal,
                request.title(),
                request.description(),
                request.dueDate() == null ? LocalDate.now() : request.dueDate(),
                request.estimatedMinutes(),
                "MANUAL",
                request.priority() == null ? 3 : request.priority()
        ));
        return taskResponse(task);
    }

    @Transactional(readOnly = true)
    public List<TaskResponse> listTasks(User principal, LocalDate date) {
        User user = managedUser(principal);
        return (date == null ? tasks.findByUserOrderByCreatedAtDesc(user) : tasks.findByUserAndDueDateOrderByPriorityAscCreatedAtDesc(user, date))
                .stream()
                .map(this::taskResponse)
                .toList();
    }

    @Transactional
    public TaskResponse completeTask(User principal, UUID taskId) {
        User user = managedUser(principal);
        TaskItem task = ownTask(user, taskId);
        task.complete();
        award(user, 50);
        return taskResponse(task);
    }

    @Transactional
    public FocusSessionResponse startFocus(User principal, StartFocusSessionRequest request) {
        User user = managedUser(principal);
        TaskItem task = request.taskId() == null ? null : ownTask(user, request.taskId());
        Goal goal = request.goalId() == null ? (task == null ? null : task.getGoal()) : ownGoal(user, request.goalId());
        return focusResponse(focusSessions.save(FocusSession.start(user, task, goal, request.mode(), request.plannedMinutes())));
    }

    @Transactional
    public FocusSessionResponse completeFocus(User principal, UUID sessionId, CompleteFocusSessionRequest request) {
        User user = managedUser(principal);
        FocusSession session = focusSessions.findByIdAndUser(sessionId, user)
                .orElseThrow(() -> new NotFoundException("Focus session not found"));
        session.complete(request.actualMinutes(), request.completed(), request.distractionCount(), request.note());
        if (request.completed()) {
            award(user, Math.min(200, 20 + request.actualMinutes() * 2));
        }
        return focusResponse(session);
    }

    @Transactional
    public JournalEntryResponse saveJournal(User principal, JournalEntryRequest request) {
        User user = managedUser(principal);
        String tags = joinTags(request.tags());
        JournalEntry entry = journalEntries.findByUserAndEntryDate(user, request.entryDate())
                .map(existing -> {
                    existing.update(request.title(), request.body(), tags, Boolean.TRUE.equals(request.aiProcessingAllowed()));
                    return existing;
                })
                .orElseGet(() -> journalEntries.save(JournalEntry.create(
                        user,
                        request.entryDate(),
                        request.title(),
                        request.body(),
                        tags,
                        Boolean.TRUE.equals(request.aiProcessingAllowed())
                )));
        award(user, 25);
        return journalResponse(entry);
    }

    @Transactional(readOnly = true)
    public List<JournalEntryResponse> listJournals(User principal) {
        return journalEntries.findTop20ByUserOrderByEntryDateDesc(managedUser(principal)).stream().map(this::journalResponse).toList();
    }

    @Transactional
    public MoodLogResponse logMood(User principal, MoodLogRequest request) {
        User user = managedUser(principal);
        MoodLog log = moodLogs.save(MoodLog.create(
                user,
                request.moodScore(),
                request.energyScore(),
                request.stressScore(),
                request.sleepQuality(),
                joinTags(request.tags()),
                request.note()
        ));
        award(user, 15);
        return moodResponse(log);
    }

    @Transactional
    public SkillResponse createSkill(User principal, CreateSkillRequest request) {
        User user = managedUser(principal);
        Goal goal = request.goalId() == null ? null : ownGoal(user, request.goalId());
        return skillResponse(learningSkills.save(LearningSkill.create(
                user,
                goal,
                request.name(),
                request.targetLevel(),
                request.confidenceScore()
        )));
    }

    @Transactional(readOnly = true)
    public List<SkillResponse> listSkills(User principal) {
        return learningSkills.findByUserOrderByCreatedAtDesc(managedUser(principal)).stream().map(this::skillResponse).toList();
    }

    @Transactional(readOnly = true)
    public List<ChallengeResponse> listChallenges() {
        return challenges.findByActiveTrueOrderByStartsOnAsc().stream().map(this::challengeResponse).toList();
    }

    @Transactional
    public void joinChallenge(User principal, UUID challengeId) {
        User user = managedUser(principal);
        Challenge challenge = challenges.findById(challengeId).orElseThrow(() -> new NotFoundException("Challenge not found"));
        if (!challengeParticipants.existsByChallengeAndUser(challenge, user)) {
            challengeParticipants.save(ChallengeParticipant.join(user, challenge));
            award(user, 100);
        }
    }

    @Transactional(readOnly = true)
    public GamificationResponse gamification(User principal) {
        User user = managedUser(principal);
        GamificationProfile profile = gamificationProfiles.findByUser(user).orElse(GamificationProfile.forUser(user));
        return new GamificationResponse(profile.getXp(), profile.getLevel(), profile.getCurrentStreak(), profile.getBestStreak(), profile.getStreakFreezes());
    }

    @Transactional(readOnly = true)
    public Map<String, Object> weeklyAnalytics(User principal) {
        User user = managedUser(principal);
        Instant weekStart = Instant.now().minusSeconds(7 * 24 * 60 * 60);
        return Map.of(
                "weeklyFocusMinutes", focusSessions.sumCompletedMinutesSince(user, weekStart),
                "todayDashboard", dashboard(user).metrics(),
                "recentMoodLogs", moodLogs.findTop14ByUserOrderByLoggedAtDesc(user).stream().map(this::moodResponse).toList(),
                "activeGoals", goals.findTop5ByUserAndStatusOrderByCreatedAtDesc(user, "ACTIVE").stream().map(this::goalResponse).toList()
        );
    }

    @Transactional
    public List<TaskResponse> generateDailyTasks(User principal, GenerateDailyTasksRequest request) {
        User user = managedUser(principal);
        LocalDate date = request.date() == null ? LocalDate.now() : request.date();
        int availableMinutes = request.availableMinutes() == null ? 60 : request.availableMinutes();
        List<Goal> activeGoals = goals.findTop5ByUserAndStatusOrderByCreatedAtDesc(user, "ACTIVE");
        List<TaskResponse> generated = new ArrayList<>();

        if (activeGoals.isEmpty()) {
            generated.add(taskResponse(tasks.save(TaskItem.create(
                    user,
                    null,
                    "Define one concrete goal",
                    "Write a measurable outcome you want to achieve in the next 30 days.",
                    date,
                    Math.min(20, availableMinutes),
                    "AI",
                    1
            ))));
            return generated;
        }

        int slot = Math.max(15, availableMinutes / Math.min(3, activeGoals.size()));
        int priority = 1;
        for (Goal goal : activeGoals.stream().limit(3).toList()) {
            generated.add(taskResponse(tasks.save(TaskItem.create(
                    user,
                    goal,
                    "Move forward on " + goal.getTitle(),
                    "Complete one focused, visible action for this goal. Keep it small enough to finish today.",
                    date,
                    slot,
                    "AI",
                    priority++
            ))));
        }
        award(user, 20);
        return generated;
    }

    @Transactional(readOnly = true)
    public CoachMessageResponse coach(User principal, CoachMessageRequest request) {
        User user = managedUser(principal);
        String message = "Based on your FocusForge history, choose the smallest next action, protect one focus block, and close the day with a short reflection.";
        List<String> suggestions = List.of(
                "Start a 25-minute focus session",
                "Complete one habit before noon",
                "Write a two-line journal entry about what blocked you"
        );
        if (request.message().toLowerCase().contains("stuck")) {
            message = "When you feel stuck, reduce the task until it feels almost too easy. Momentum first, optimization second.";
        }
        return new CoachMessageResponse(message + " Coach tone: " + user.getCoachTone() + ".", suggestions);
    }

    private void award(User user, int points) {
        GamificationProfile profile = gamificationProfiles.findByUser(user).orElseGet(() -> GamificationProfile.forUser(user));
        profile.award(points);
        gamificationProfiles.save(profile);
    }

    private User managedUser(User principal) {
        return users.findById(principal.getId()).orElseThrow(() -> new NotFoundException("User not found"));
    }

    private Goal ownGoal(User user, UUID id) {
        return goals.findByIdAndUser(id, user).orElseThrow(() -> new NotFoundException("Goal not found"));
    }

    private Habit ownHabit(User user, UUID id) {
        return habits.findByIdAndUser(id, user).orElseThrow(() -> new NotFoundException("Habit not found"));
    }

    private TaskItem ownTask(User user, UUID id) {
        return tasks.findByIdAndUser(id, user).orElseThrow(() -> new NotFoundException("Task not found"));
    }

    private GoalResponse goalResponse(Goal goal) {
        return new GoalResponse(
                goal.getId(),
                goal.getTitle(),
                goal.getDescription(),
                goal.getCategory(),
                goal.getStatus(),
                goal.getTargetDate(),
                goal.getProgressPercent().doubleValue()
        );
    }

    private HabitResponse habitResponse(Habit habit, LocalDate date) {
        return new HabitResponse(
                habit.getId(),
                habit.getTitle(),
                habit.getCategory(),
                habit.getGoal() == null ? null : habit.getGoal().getId(),
                habit.getFrequencyRule(),
                habit.getReminderTime(),
                habit.isActive(),
                habitCheckins.findByHabitAndCheckinDate(habit, date).map(HabitCheckin::isCompleted).orElse(false)
        );
    }

    private TaskResponse taskResponse(TaskItem task) {
        return new TaskResponse(
                task.getId(),
                task.getTitle(),
                task.getDescription(),
                task.getStatus(),
                task.getDueDate(),
                task.getEstimatedMinutes(),
                task.getSource(),
                task.getPriority(),
                task.getGoal() == null ? null : task.getGoal().getId()
        );
    }

    private FocusSessionResponse focusResponse(FocusSession session) {
        return new FocusSessionResponse(
                session.getId(),
                session.getTask() == null ? null : session.getTask().getId(),
                session.getGoal() == null ? null : session.getGoal().getId(),
                session.getMode(),
                session.getPlannedMinutes(),
                session.getActualMinutes(),
                session.getStartedAt(),
                session.getEndedAt(),
                session.isCompleted(),
                session.getDistractionCount()
        );
    }

    private JournalEntryResponse journalResponse(JournalEntry entry) {
        return new JournalEntryResponse(
                entry.getId(),
                entry.getEntryDate(),
                entry.getTitle(),
                entry.getBody(),
                splitTags(entry.getTags()),
                entry.isAiProcessingAllowed()
        );
    }

    private MoodLogResponse moodResponse(MoodLog log) {
        return new MoodLogResponse(log.getId(), log.getLoggedAt(), log.getMoodScore(), log.getEnergyScore(), log.getStressScore(), log.getSleepQuality());
    }

    private SkillResponse skillResponse(LearningSkill skill) {
        return new SkillResponse(
                skill.getId(),
                skill.getGoal() == null ? null : skill.getGoal().getId(),
                skill.getName(),
                skill.getTargetLevel(),
                skill.getConfidenceScore()
        );
    }

    private ChallengeResponse challengeResponse(Challenge challenge) {
        return new ChallengeResponse(
                challenge.getId(),
                challenge.getTitle(),
                challenge.getDescription(),
                challenge.getVisibility(),
                challenge.getCategory(),
                challenge.getStartsOn(),
                challenge.getEndsOn(),
                challenge.getRewardXp()
        );
    }

    private String joinTags(List<String> tags) {
        return tags == null ? "" : String.join(",", tags);
    }

    private List<String> splitTags(String tags) {
        if (tags == null || tags.isBlank()) {
            return List.of();
        }
        return List.of(tags.split(","));
    }
}

