# 📗 DailyRoutineApp — User Manual

**Version 3.1** · A friendly, full-stack habit & task tracker that helps you become productive and look forward to your life goals.

> **Our motto:** this app isn't a to-do list that nags you. It's a *coach* that turns small daily wins into momentum — so every day you feel one step closer to the life you want.

---

## What's new in v3.1

A cleaner, more compact design that gives you more room to work:

- **Compact login & register screens** — less padding, smaller mascot, tighter field spacing. Everything fits on screen without scrolling.
- **Registration success dialog** — when your account is created, a cheerful dialog with the Blaze mascot confirms "Account Created!" and takes you straight to login. No more confusing snackbar messages.
- **Tighter dashboard** — all sections (streak, goal, challenge, quests, stats) use less vertical space so you see more at a glance.
- **Blaze mascot** — a friendly animated flame spirit appears on the splash, login, dashboard greeting (reacts to your streak and XP), and now the registration success dialog.

---

## What's new in v3

Behind-the-scenes improvements that make the app more secure and easier to use:

- **Improved input validation** — the app now gives you clearer error messages when you enter an invalid email, a password that's too short, or a task title that's too long. This helps you fix issues faster.
- **Better error handling** — fewer unexplained crashes. When something goes wrong on the server, you'll see a friendlier message instead of a blank screen.
- **Session management** — the app now detects when your login has expired and smoothly brings you back to the login screen (instead of silently failing). Just log in again and your data is right where you left it.
- **On phones: server address** — if you're running the app on a phone connected to your PC, the app can now be configured to point at your PC's address without rebuilding. (This feature is currently available in development builds only.)

---

## What's new in v2

The whole app got a visual refresh with a real design system behind it. The big changes you'll notice:

- A **gradient brand splash** when you open the app (icon scale + slide-in wordmark on a soft glow background).
- **Glass cards & gradient hero banners** everywhere — the streak card, daily challenge, gems wallet, leaderboard league, and XP bar are all full-color gradient surfaces.
- **Animated progress rings** for your daily XP goal and today's habit progress.
- **Smooth counters** — XP, gems, and streak numbers tween into place instead of snapping.
- **Polished dark mode** with proper contrast on every gradient and every surface.
- **Skeleton loaders** while data loads (Tasks, Habits, Dashboard).
- **Honesty moment** ("*What did you actually do?*") now uses the same dialog everywhere, with gradient icon and brand-consistent copy.
- **Pomodoro timer** with a mode-aware gradient ring (indigo for focus, sunset orange for break) and live sessions/minutes counter.
- **Analytics** now shows a stacked bar chart (tasks vs habits) and a "today" pill in the weekly table.
- **Leaderboard** top 3 get podium medals with shadows, your row is tinted with the primary color, and league tiers have a hero banner.
- **Responsive navigation** — wide labels on the rail on big screens, bottom `NavigationBar` on phones, smooth `AnimatedSwitcher` between tabs.

---

## Table of Contents

1. [Welcome to DailyRoutineApp](#1-welcome-to-dailyroutineapp)
2. [Getting Started](#2-getting-started)
3. [The Home Dashboard](#3-the-home-dashboard)
4. [Tasks](#4-tasks)
5. [Daily Challenge](#5-daily-challenge)
6. [Habit Tracker](#6-habit-tracker)
7. [Focus Timer (Pomodoro)](#7-focus-timer-pomodoro)
8. [Analytics](#8-analytics)
9. [Quests](#9-quests)
10. [Leaderboard & Leagues](#10-leaderboard--leagues)
11. [Rewards Store](#11-rewards-store)
12. [Profile & Achievements](#12-profile--achievements)
13. [Gamification Rules](#13-gamification-rules)
14. [Honesty & "How do we know you really did it?"](#14-honesty--how-do-we-know-you-really-did-it)
15. [The Streak & Streak Freeze](#15-the-streak--streak-freeze)
16. [Troubleshooting](#16-troubleshooting)
17. [Running the Project](#17-running-the-project)
18. [Developer Notes](#18-developer-notes)

---

## 1. Welcome to DailyRoutineApp

DailyRoutineApp combines a **task manager**, **habit tracker**, **daily challenges**, and a **focus timer** with a gentle gamification layer (XP, gems, streaks, quests, leaderboards) — all wrapped in a colorful, modern interface with light and dark themes.

It runs on **web, Android, iOS, and desktop**, powered by a Spring Boot backend and a Flutter frontend.

### Why it exists
Most trackers punish you for missing a day. DailyRoutineApp is built on encouragement:
- **Every small win counts** — tasks, habits, challenges, and focus sessions all give XP and gems.
- **Streaks forgive** — a missed day can be covered by a Streak Freeze bought with gems.
- **Reflection over policing** — instead of surveilling you, it gently asks *"what did you actually do?"* and keeps those honest lines as your personal win log.

---

## 2. Getting Started

### Register a new account
1. Open the app.
2. Tap **Create Account**.
3. Enter your **name**, **email**, and **password** (min 6 characters).
4. Tap **Create account** — a success dialog with the Blaze mascot confirms your account was created.
5. Tap **Go to Login** and sign in with your new credentials.

### Login
1. Enter your email and password.
2. Tap **Login**.
3. Your session is remembered, so the next time you open the app you go straight to your dashboard.

> **Session note (v3):** your login is valid for about **1 hour**. If the app finds an expired session (e.g. you opened it after a long time), it will sign you out and return you to the login screen — just log in again and you'll pick up right where you left off. Your data is never lost.

> 💡 Every account is private — you only ever see your own tasks, habits, and reflections. Other users appear only on the leaderboard (by name and XP).

---

## 3. The Home Dashboard

The dashboard is your daily cockpit. From the top:

- **Greeting + date** — "Good morning, Karthick! 👋" with today's date, your avatar, and the **Blaze mascot** (a friendly flame spirit that reacts to your streak and XP).
- **Gems chip** — tap to jump straight to the Rewards Store.
- **Quote of the day** — a motivational quote on a gradient background with a giant quote-mark watermark.
- **Quick links** — Leaderboard and Store cards with tinted borders.
- **Streak hero** — gradient flame card with your current streak, best streak, and freezes you own.
- **Daily XP goal** — animated progress ring (gradient when in progress, green checkmark when done) with a one-tap "change goal" control.
- **Today's challenge** — gradient hero (indigo → pink) with the challenge title, description, difficulty, and a one-tap **Complete** button.
- **Daily quests** — quest tiles with gradient icons, animated progress bars, and a green **Claim** button when ready.
- **Your level** — gradient XP bar with progress %, XP-to-next-level, and current level/XP pills.
- **Today at a glance** — three stat tiles (Total tasks, Done, Pending) with animated counters.

The bottom navigation (or side rail on desktop/web) switches between **Dashboard, Tasks, Habits, Focus, Analytics**, and **Profile**. The full app lives behind a `Material 3` design system — every screen speaks the same visual language.

---

## 4. Tasks

### Create a task
Tap the **+ Add Task** floating button to open a polished bottom sheet:
- **Title** (required)
- **Description** (optional)
- **Category** — Personal, Work, Health, Learning, Finance, General (color-coded chips)
- **Priority** — High, Medium, Normal, Low (color-coded chips)

A drag handle, gradient header icon, and large primary CTA keep the sheet feeling premium.

### Complete a task
Tap the **empty circle** next to the task. Two things happen:
1. The shared `ReflectionDialog` opens — *"What did you actually do?"* One honest line about your real action. It's **optional** (you can Skip), private, and becomes part of your **Recent Wins** memory.
2. You earn **+10 XP** and **+2 💎 gems** and a confetti celebration pops.

> ⚠️ **Honest pacing:** the app kindly holds off if you try to check a task off within seconds of creating it — "Take a real moment to actually do it." This keeps your numbers honest and your streaks real.

### Edit / Delete
- Tap a pending task (or the ✏️ icon) to edit.
- Use the 🗑️ icon to delete (with confirmation + undo safety snackbar).

### Filters & hero
Filter tasks by category using the chips at the top. Above the list sits a **Today’s momentum** hero card with an animated progress ring showing your done/total ratio.

### The reflection dialog (shared)
Every place the app asks for honesty — finishing a task, completing the daily challenge — uses the **same** dialog. That keeps the wording consistent and means the next time you see it, you already know how it works.

---

## 5. Daily Challenge

Each day the app assigns a small challenge (e.g. "Read for 20 minutes", "Stretch for 10 minutes").

1. Do it in real life.
2. On the dashboard tap **Complete**.
3. Write **one honest line** about what you did (again, optional).
4. Earn **+20 XP**, gems, and **update your streak**.

Completed challenges with your honest reflections appear in **Profile → Recent Wins** for 14 days.

---

## 6. Habit Tracker

- Create recurring habits with a name and an emoji icon (📖 Read, 🧘 Meditate, 💧 Drink water…).
- Each day, tap the habit to **check in** — earns **+5 XP**.
- A **7-day strip** shows your week at a glance (✓ on days you kept it).

---

## 7. Focus Timer (Pomodoro)

- 25-minute focus sessions with a **5-minute break mode**.
- The ring changes gradient by mode (indigo for focus, sunset orange for break) and pulses with a soft outer glow.
- A **sessions-today** and **minutes-focused** stat pair under the ring updates live as you work.
- Finish a full session to earn **+15 XP** and **+3 💎** — a custom gradient celebration dialog appears (not the plain Material one).

---

## 8. Analytics

- **Three summary tiles** at the top: Tasks done, Habit check-ins, Best day.
- **Stacked weekly bar chart** — purple/pink (tasks) under green (habits) so you can read both numbers per day.
- **Today highlight** — the matching row in the weekly table is tinted with the primary color and tagged with a 📍 **TODAY** pill.
- Best-day highlight and totals for the last 7 days.

---

## 9. Quests

Quests are Duolingo-style daily challenges that reward **gems**:
- "Complete 3 tasks"
- "Check in 2 habits"
- "Win the daily challenge"
- "Earn 30 XP"

Progress tracks automatically as you live your day. When a quest is done, tap **Claim** to bank the XP and gems.

---

## 10. Leaderboard & Leagues

- A gradient **league banner** at the top shows your tier (Bronze → Silver → Gold → Sapphire → Ruby → Emerald → Diamond) and your rank this week.
- A second hero card shows **your** entry — avatar, name, lifetime XP, gems, and weekly XP with a big rank number.
- The full standings list uses:
  - **Podium medals** for the top 3 (gradient-filled circles with shadows).
  - A **tinted row** for your own entry so you can spot yourself at a glance.
  - A small **XP pill** on every row instead of plain text.

Friendly competition — but remember, the real goal is your own streak, not someone else's score.

---

## 11. Rewards Store

Spend your hard-earned gems in the store:
- **Gems wallet** — gradient hero card with your current balance and how many streak freezes you already own.
- **Streak Freeze (20 💎)** — keeps your streak alive for one missed day. Auto-applied.
- **Emoji avatars** — customize the face you show on the leaderboard and profile.
- A "coming soon" tease for **XP boosts**, **Double XP weekends**, and **new avatars**.

---

## 12. Profile & Achievements

The Profile screen shows everything about your journey:
- **Hero card** with your avatar (tap to change), name, email, and Level/XP pills.
- **XP bar** — your progress toward the next level.
- **Wallet card** — Gems / Freezes / Daily goal with a chevron to the Store.
- **Quick links** — Leaderboard and Store.
- **Streaks & Habits** stat row + **Tasks** stat row (with animated counters).
- **Recent Wins** — your honest reflections from tasks and challenges over the last 14 days, each in a list tile with a trophy bubble.
- **Achievements grid** — 3-column glow badges; unlocked badges have an orange gradient ring, locked ones get a 🔒 corner badge.
- **Dark / Light mode** toggle (tap the row or use the switch).
- **Logout** — full-width outlined button in red.

---

## 13. Gamification Rules

| Action                 | XP   | Gems |
|------------------------|------|------|
| Complete a task        | +10  | +2   |
| Complete a challenge   | +20  | +2   |
| Habit check-in         | +5   | +1   |
| Focus session (25 min) | +15  | +3   |
| Claim a daily quest    | varies | varies |

- **Level** = `XP / 100 + 1` (Level 1 → 2 needs 100 XP, and so on).
- **Gems** 💎 are earned alongside XP and spent in the Rewards Store.
- **Badges**: First Task, Task Rookie (10), Task Master (50), On Fire (3-day streak), Unstoppable (7-day), Legendary (30-day), Rising Star (level 5), Superstar (level 10), Habit Builder, Consistent (10 check-ins).

---

## 14. Honesty & "How do we know you really did it?"

**Honest answer: we can't *force* anyone to be honest — and we don't want to. Trust is the whole point.**

Here's what we do instead, all built to *encourage* honesty rather than police it:

1. **The anti-cheat nudge** — you can't check off a task within 30 seconds of creating it. Instant "done" is simply blocked with a friendly nudge: *"Take a real moment to actually do it."*
2. **The honesty moment** — when you complete a task or challenge, the app asks *"What did you actually do?"* Writing one line about your real action:
   - makes the win *real* in your own mind,
   - creates a memory you can look back on (your **Recent Wins** log),
   - and gently deters empty checkmarks — because nobody wants to fake a memory of themselves.
3. **Streaks that forgive** — we know life happens. A Streak Freeze (bought with gems) lets you miss a day without losing your streak, so you never feel forced to cheat.
4. **You can always Skip** — reflection is a gift to yourself, never a requirement.

The philosophy: **a streak you earn honestly is worth more than a number you inflate.** The app is your coach, not your judge.

---

## 15. The Streak & Streak Freeze

- Complete your **daily challenge** (or log activity) on consecutive days to grow your streak.
- **Longest streak** is tracked forever as a badge-worthy achievement.
- If you know you'll miss a day, buy a **Streak Freeze** (20 💎) beforehand — it covers one missed day so your streak survives.

---

## 16. Troubleshooting

**"I can't log in"**
- Double-check your email/password. Passwords are stored securely (BCrypt) and can't be recovered — you may need a new account.
- If you see "Invalid credentials" but you're sure the details are right, your account may have been created with a different email. Try registering again with the exact email you used.

**"The app won't connect"**
- Make sure the backend is running on `http://localhost:8080`.
- On a phone/emulator, the backend URL must be reachable (use your machine's IP, not `localhost`).
- In debug builds, you can tap the gear icon on the login screen to change the server address without rebuilding.

**"Everything loads but my tasks/profile are empty / I can't add anything"**
- This is usually an **expired session** (login lasts ~1 hour). The app now auto-signs you out in this case — log back in and everything returns. If you're not being signed out, close and reopen the app once.

**"On my phone the app can't reach the backend"**
- Phone and PC must be on the **same WiFi** (not mobile data).
- The PC must be **on**, with the backend running (Docker: `docker compose up -d` in `dailyroutine_Backend`).
- The installed APK must have been built with your PC's IP, e.g. `flutter build apk --release --dart-define=API_URL=http://192.168.0.6:8080`.
- In debug builds, try the gear icon on the login screen to update the server URL.

**"My numbers reset / look weird"**
- The backend stores your data in PostgreSQL. If the database is recreated, data resets.
- Streak freezes only apply to *missed* days — they don't move your streak forward.

**"The 'done' button won't work on a fresh task"**
- That's the anti-cheat nudge. Do the task, then come back — it works after a real moment.

---

## 17. Running the Project

### Backend (Spring Boot)
```bash
cd dailyroutine_Backend
# Option A — Docker (recommended, v3; starts PostgreSQL too):
cp .env.example .env        # set your JWT_SECRET and POSTGRES_PASSWORD
docker compose up -d --build     # serves http://localhost:8080

# Option B — plain Maven (needs local PostgreSQL + the "dailyroutine" DB):
# 1. Make sure PostgreSQL is running and the "dailyroutine" DB exists
# 2. Set JWT_SECRET env var and update src/main/resources/application.properties
mvn clean install
mvn spring-boot:run        # serves http://localhost:8080
```

### Frontend (Flutter)
```bash
cd dailyroutine_Frontend
flutter pub get
flutter run -d chrome      # web
flutter run                # connected device/emulator
# Production build:
flutter build web
# Android APK for a physical phone (v3): use your PC's LAN IP
flutter build apk --release --dart-define=API_URL=http://<PC-LAN-IP>:8080
```

---

## 18. Developer Notes

### Design system (v2)
- All UI lives behind `lib/theme/app_theme.dart` — color tokens (`AppColors`), spacing/radii/motion (`AppSpacing`), and Material 3 `ThemeData` for light + dark.
- Reusable primitives in `lib/widgets/`:
  - `GlassCard` — soft surface with optional gradient + hero shadow.
  - `GradientPill` (+ `GradientPill.tonal`) — chips with gradient or tinted background.
  - `SectionHeader` — title + icon + subtitle + optional trailing pill.
  - `EmptyState` (+ `SkeletonTile`) — empty list visuals and shimmering loaders.
  - `AnimatedCounter` — tween counter for XP, gems, streak values.
  - `ProgressRing` — animated radial ring with gradient fill.
  - `WeekStrip` — 7-day habit strip with today highlight.
  - `XpBar`, `StatCard`, `QuoteBanner` — refined with the new tokens.
  - `ReflectionDialog` — shared honesty-moment dialog.
  - `Celebration` — Duolingo-style confetti overlay.
  - `BlazeMascot` — animated flame spirit with 7 mood states (idle, happy, celebrating, encouraging, sleepy, welcome, worried). Used on splash, login, dashboard, and registration success dialog.

### Conventions
- **Backend:** Spring Boot 4, Java 21, PostgreSQL, Spring Security + JWT, BCrypt (12 rounds).
- **Frontend:** Flutter (Material 3), StatefulWidget + ValueNotifier, `http` package, `flutter_secure_storage` for tokens, `shared_preferences` for settings.
- **API root:** `/api` — auth, tasks, habits, challenges, quests, leaderboard, streak, analytics, users (profile/xp/gems/avatar/xp-goal/streak-freeze).
- **Keeping docs fresh:** every feature change must be reflected in **both** this manual and the `README.md`.
- **Keeping UI consistent:** new screens should compose the design system primitives above instead of inventing new ad-hoc styles. If a new pattern needs to be introduced, add it as a primitive in `lib/widgets/` and reference it from the docs.

---

**Happy Routine Building! 🎯** — Every honest tick is a step toward the life you're looking forward to.
