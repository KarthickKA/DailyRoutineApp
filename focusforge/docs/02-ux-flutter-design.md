# FocusForge UX and Flutter Design

## 1. Design Direction

FocusForge should feel focused, calm, and capable. The interface should prioritize daily execution and quick reflection over decorative dashboards.

### Visual System

| Element | Recommendation |
| --- | --- |
| Color | Neutral foundation with purposeful accents: green for progress, blue for focus, amber for energy, rose for risk |
| Typography | Inter, SF Pro, or Flutter default Material 3 text scale |
| Shape | 8 px radius for cards, 12 px only for primary bottom sheets and modals |
| Motion | Subtle completion feedback, timer transitions, streak celebration kept short |
| Accessibility | WCAG AA contrast, screen reader labels, dynamic text support, haptic feedback controls |

## 2. Information Architecture

Primary navigation uses a bottom tab bar:

1. Today
2. Focus
3. Progress
4. Coach
5. Profile

Secondary destinations:
- Habits
- Goals
- Tasks
- Journal
- Mood
- Learning
- Challenges
- Rewards
- Subscription
- Settings

## 3. Flutter Screen Designs

### Splash and Auth

Screens:
- Splash
- Welcome
- Login
- Register
- Forgot Password
- Verify Email
- OAuth Callback

UX:
- Welcome screen emphasizes the immediate value: "Turn your goals into today’s focused actions."
- Auth supports email/password, Apple, Google.
- After login, silently refresh profile, subscription, and onboarding status.

### Onboarding Flow

Steps:
1. Select persona: student, developer, professional, creator, entrepreneur.
2. Select top goals: study, fitness, career, content, business, wellness, learning.
3. Pick focus style: Pomodoro, deep work, flexible sessions.
4. Pick daily planning time and notification preferences.
5. Choose AI coach tone: direct, gentle, analytical, energetic.
6. Generate starter plan.

Output:
- 1 primary goal
- 3 starter habits
- 1 focus template
- 1 AI-generated task for today

### Today Dashboard

Purpose: one screen that answers "What should I do next?"

Sections:
- Daily readiness: mood, energy, sleep quick check
- AI top task
- Today’s habits
- Active goals and milestones
- Upcoming focus block
- Journal prompt
- Rewards progress

Actions:
- Start focus
- Complete task
- Check habit
- Log mood
- Write journal
- Ask coach

### Focus Screen

States:
- Setup: choose task/goal, duration, music/silent, distraction plan
- Running: timer, pause, abandon, add distraction note
- Break: guided reset, breathing prompt
- Complete: XP earned, notes, next suggestion

Controls:
- Timer duration stepper
- Pomodoro/deep work segmented control
- Goal/task picker
- Start, pause, complete buttons

### Habits Screen

Views:
- Today list
- Calendar heatmap
- Habit details
- Create/edit habit

Habit detail:
- Completion rate
- Current/best streak
- Reminder schedule
- Linked goal
- Notes and skips

### Goals Screen

Views:
- Goal list grouped by active, paused, completed
- Goal detail timeline
- Milestones
- Linked habits/tasks/focus sessions
- Weekly review

Create goal:
- Title
- Category
- Desired outcome
- Deadline
- Milestones
- AI breakdown toggle

### Journal Screen

Views:
- Daily editor
- Prompt library
- Past entries
- AI summary for Pro users

Privacy:
- Lock private entries locally
- AI processing opt-in per entry

### Mood Screen

Inputs:
- Mood score 1-5
- Energy 1-5
- Stress 1-5
- Sleep quality 1-5
- Tags
- Note

Outputs:
- Mood trend
- Correlation with focus and habits
- Burnout risk signal

### Learning Screen

Views:
- Skills
- Resources
- Study sessions
- Progress by skill
- Confidence trend

Actions:
- Add course/book/video
- Log learning session
- Link to goal
- Generate study plan

### Coach Screen

Modes:
- Daily plan
- Ask coach
- Weekly review
- Recovery plan
- Goal breakdown

Coach UX:
- Show why a suggestion was made.
- Make every suggestion editable.
- Provide quick feedback buttons: useful, irrelevant, too hard, too easy, not today.

### Challenges Screen

Views:
- Discover
- My challenges
- Leaderboard
- Challenge detail

Challenge detail:
- Rules
- Duration
- Daily check-in
- Participants
- Rewards

### Rewards Screen

Views:
- Level progress
- Badges
- Quests
- Reward shop
- Streak recovery tokens

### Analytics Dashboard

Mobile dashboard:
- Weekly focus minutes
- Habit completion rate
- Goal progress
- Mood trend
- Learning hours
- AI task acceptance
- Best focus days and hours

Pro dashboard:
- Correlations
- Long-term trend
- Custom date ranges
- Export

### Admin Panel

Web-first internal tool:
- User management
- Subscription status
- Challenge moderation
- Content templates
- AI prompt versions
- Abuse reports
- Notification campaigns
- Analytics overview
- Support impersonation with audit trail

## 4. Flutter Architecture

Recommended stack:
- Flutter 3.x
- Material 3
- Riverpod for state management
- GoRouter for navigation
- Dio for HTTP
- Freezed and json_serializable for models
- Drift or Isar for offline cache
- Firebase Messaging for push
- Sentry or Firebase Crashlytics for crash reporting
- PostHog or Mixpanel SDK for analytics

### Feature-First Structure

Each feature uses:

```text
features/habits/
  data/
    habit_api.dart
    habit_repository_impl.dart
    dto/
  domain/
    habit.dart
    habit_repository.dart
    usecases/
  presentation/
    screens/
    widgets/
    controllers/
```

### State Rules

| State | Tool |
| --- | --- |
| App/session state | Riverpod providers |
| Server state | Repository + cache |
| Forms | Controller/state notifier |
| Timer state | Dedicated focus session controller with lifecycle hooks |
| Offline queue | Local database + sync service |

### Offline Strategy

Offline-capable:
- Habit check-ins
- Mood logs
- Journal drafts
- Focus sessions
- Task completion

Sync approach:
- Client writes to local outbox.
- Sync service retries with idempotency keys.
- Backend accepts duplicate-safe commands.
- Conflicts resolve by latest valid event unless user-authored content conflicts, where the client prompts.

