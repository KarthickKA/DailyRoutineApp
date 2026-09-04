# 🧠 DailyRoutineApp — Knowledge Transfer (KT) Document

**Audience:** developers taking over or extending the project.
**Version:** 4.1 · **Last updated:** 2026-08-24
**Related docs:** [`README.md`](README.md) (setup/API) · [`USER_MANUAL.md`](USER_MANUAL.md) (user-facing)

---

## v4 changelog (Security audit & hardening, runtime server config, 2026-08-20)

### What's new in v4.1 (UI compaction & success dialog, 2026-08-24)

This release **compacts all screens** to reduce wasted vertical space and adds a **registration success dialog**.

- **Login screen compacted:**
  - Header padding reduced (64→48 top, 44→28 bottom); mascot 110→80px; title 32→28px.
  - Form spacing tightened (24→18/10 between fields); button height 54→48px.
  - Orb sizes reduced (120/140→100/110). Brand panel subtitle text 15→14px.
  - Result: ~350px saved; entire login fits on screen without scrolling.
- **Register screen compacted:**
  - Header text 26→22px; icon 18→16px; top padding 28→20px.
  - Form field gaps 12→10px; button height 54→48px.
  - **New: Success dialog** (`_showSuccessDialog()`): `AlertDialog` with `BlazeMascot(mood: happy, size: 80)`, "Account Created!" title, welcome message, and "Go to Login" button. Replaces the old snackbar + `Navigator.pop()` flow.
- **Dashboard compacted:**
  - Section gaps reduced: 18→12px, 24→16px throughout.
  - Streak card: padding 20→16, icon container 56→50, emoji 30→26, streak number 32→28, text sizes reduced.
  - Goal card: padding 18→14, progress ring 72→64, title 16→14, subtitle 13→12.
  - Daily challenge card: padding 20→16, icon 18→16, title 18→16, description 13→12, badge pill 11→10.
  - Quest tiles: padding 14→12, icon 46→40, title 14→13, progress bar height 6→5, progress text 11→10.
  - Quick links: padding 14→12, icon 20→18, title 14→13, subtitle 11→10, arrow 12→11.
  - Header: greeting 13→11, name 26→22, mascot 56→48, avatar radius 22→18, gems chip 15→13.
- **Blaze mascot:** `lib/widgets/mascot/blaze.dart` — CustomPainter flame spirit with 7 mood states, used on splash, login, dashboard greeting, and now the registration success dialog.
- **`initBaseUrl()` priority fix (v4.1):** Compile-time `--dart-define=API_URL` now always overrides stored SharedPreferences value, preventing stale-URL bugs on in-place APK updates.

---

This release performs a **comprehensive security audit** (56 issues found across backend, frontend, Docker) and fixes every critical and high-severity item, plus two UX improvements.

### What's new
- **Backend security hardening:**
  - `JwtUtil.java`: JWT secret moved to env var `JWT_SECRET` (no more hardcoded secret in properties). `@PostConstruct` initializes from env; falls back to random UUID if unset. New `isTokenValid()` method.
  - `SecurityConfig.java`: CORS restricted to configurable `cors.allowed-origins` (was `*`). Credentials limited to `Authorization` + `Content-Type` headers only. BCrypt rounds 10→12.
  - `WebConfig.java`: Duplicate CORS config removed (emptied to `WebMvcConfigurer` only).
  - `JwtFilter.java`: Handles `ExpiredJwtException`, `MalformedJwtException`, `SignatureException` with proper JSON 401 responses instead of swallowing errors. Public paths use flexible prefix matching.
  - `AuthController.java`: Login `LoginDto` record with `@Email`, `@NotBlank`, `@Size` validation. User enumeration fixed (same "Invalid credentials" for missing user vs wrong password).
  - `GlobalExceptionHandler.java` (new): Handles `MethodArgumentNotValidException`, `SecurityException`, `AccessDeniedException`, `RuntimeException`, and generic `Exception` with structured JSON errors.
  - `User.java`: `@NotBlank`, `@Email`, `@Size` validation on name, email, password, avatar fields.
  - `Task.java`: `@NotBlank`, `@Size` validation on title, description, category, priority, completionNote.
  - `HabitController.java`: Ownership checks via `checkOwnership()` method. `HabitDto` validation record with `@NotBlank`/`@Size`.
  - `DailyChallengeController.java`: Challenge creation blocked for regular users (403). Completion verifies ownership.
  - `application.properties`: Secrets externalized via `${JWT_SECRET:}`, `${DB_USERNAME:postgres}`, `${DB_PASSWORD:}` env vars. `show-sql=false`.
- **Frontend security hardening:**
  - `api_service.dart`: Token storage migrated from `SharedPreferences` to `FlutterSecureStorage` (Android Keystore / iOS Keychain). Added `static const _secureStorage`. Public `token` getter. `initBaseUrl()` for runtime URL config via SharedPreferences (`api_base_url`).
  - `main.dart`: `_decide()` uses `ApiService.token` (secure storage) instead of SharedPreferences. Removed unused `shared_preferences` import.
  - `login_screen.dart`: Server config gear icon (debug-only, `kDebugMode`) with `_showServerConfig()` dialog for runtime URL override. Email format regex validation. `maxLength` on email (254) and password (128).
  - `register_screen.dart`: Name length (2-100), email format, password length (6-128) validation. `maxLength` constraints.
  - `add_edit_task_sheet.dart`: `maxLength` on title (200), description (2000).
- **Docker security:**
  - `docker-compose.yml`: PostgreSQL port 5432 no longer exposed to host. All secrets from env vars.
  - `.env` created with generated strong secrets (JWT + DB password). `.env.example` as template.
  - `.gitignore` updated: `.env`, `*.env`, `target/classes/application.properties` excluded.
- **UX fixes:**
  - `lib/helpers/snackbar_helper.dart` (new): Global `rootScaffoldKey` (`GlobalKey<ScaffoldMessengerState>`) + `showAppSnackBar()` — eliminates snackbar overlap when multiple snackbars fire simultaneously.
  - `home_shell.dart`: `ScaffoldMessenger(key: rootScaffoldKey, child: Scaffold(...))` wires the global key.
  - All screens updated to use `showAppSnackBar()` instead of `ScaffoldMessenger.of(context).showSnackBar()`.
- **Bug fix:** Java record accessors in `HabitController` — `body.getName()` → `body.name()` (records use canonical accessors, not getters).

### How to run everything (v4)
```bash
# 1) Start backend + DB in Docker
cd dailyroutine_Backend
cp .env.example .env        # edit with your own secrets (or use auto-generated ones)
docker compose up -d --build

# 2) Find your PC's LAN IP (Windows)
Get-NetIPConfiguration | ? { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq 'Up' }

# 3) Build phone APK pointing at that IP
cd dailyroutine_Frontend
flutter build apk --release --dart-define=API_URL=http://<LAN-IP>:8080

# 4) Install on phone
flutter install -d <device-id>
```

> **Runtime server config (debug builds):** In debug builds, a gear icon on the login screen opens a dialog to change the server URL at runtime (stored in SharedPreferences as `api_base_url`). This avoids rebuilds when your LAN IP changes. Release builds hide this icon — rebuild with `--dart-define=API_URL=...` is needed. To make it available in release builds, remove the `kDebugMode` guard in `login_screen.dart`.

---

## v3 changelog (Docker deploy + session expiry handling, 2026-08-16)

This release makes the app **runnable on a physical phone without any cloud hosting** and fixes the silent "everything loads, nothing works" failure after the JWT expires.

### What's new
- **Docker deployment for the backend:** `dailyroutine_Backend/Dockerfile` (multi-stage Maven build → JRE runtime image) + `docker-compose.yml` (PostgreSQL + app, health-gated startup, named volume for DB data). Run with `docker compose up -d --build` — no local Java/Postgres needed.
- **Android manifest:** added `INTERNET` permission to `main/AndroidManifest.xml` (was debug/profile only), so release APKs can reach the backend. `usesCleartextTraffic="true"` already present for LAN HTTP.
- **Session expiry handling (the big bug fix):** the JWT lives **1 hour** (`JwtUtil.java`), but the app stored the token and never checked it — every authenticated call silently failed after expiry (home rendered, but profile/tasks/add all broke).
  - `ApiService._send(...)` now wraps every authenticated request; on **401** it clears the token and fires `ApiService.sessionExpired` (a `ValueNotifier`).
  - `HomeShell` listens to `sessionExpired` and auto-navigates to `LoginScreen` (fade transition, stack cleared).
  - `SplashScreen` now calls `ApiService.validateToken()` (a lightweight `GET /api/users/profile` with 10s timeout) before routing — a stale/expired token sends the user to login instead of the broken Home.
- **Release build recipe for phones:** `flutter build apk --release --dart-define=API_URL=http://<PC-LAN-IP>:8080` — the APK talks to the backend running on your PC over the same WiFi.

### How to run everything (PC + phone on same WiFi)
```bash
# 1) Start backend + DB in Docker (laptop must stay on)
cd dailyroutine_Backend
docker compose up -d --build      # postgres :5432, app :8080

# 2) Find your PC's LAN IP (Windows)
Get-NetIPConfiguration | ? { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq 'Up' }

# 3) Build phone APK pointing at that IP
cd dailyroutine_Frontend
flutter build apk --release --dart-define=API_URL=http://<LAN-IP>:8080

# 4) Install on phone (transfer app-release.apk, or via USB debugging):
flutter install -d <device-id> --dart-define=API_URL=http://<LAN-IP>:8080
```

> ⚠️ **No hosting means:** the backend runs on your PC. If the laptop is off, or the phone is on mobile data / a different WiFi, the app can't load anything. This is by design — real always-available hosting requires renting a server.

---

## v2 changelog (UI revamp, 2026-08-14)

This release is a **frontend-only refresh** that introduces a real design system. The API, data model, and business rules are unchanged.

### What's new
- `lib/theme/app_theme.dart` — refactored Material 3 theme with explicit tokens (`AppColors`, `AppSpacing`), gradient tokens, dark-mode parity, and tuned component themes (cards, inputs, buttons, snackbars, dialogs, chips, navigation).
- New reusable widgets in `lib/widgets/`:
  - `glass_card.dart` — `GlassCard` and `InsetTile`.
  - `gradient_pill.dart` — `GradientPill` + `GradientPill.tonal`.
  - `section_header.dart` — `SectionHeader`.
  - `empty_state.dart` — `EmptyState` + `SkeletonTile`.
  - `animated_counter.dart` — `AnimatedCounter` + `ProgressRing`.
  - `week_strip.dart` — `WeekStrip`.
  - `reflection_dialog.dart` — shared honesty-moment dialog (was a private class inside `dashboard_screen.dart`).
- Screens rebuilt against the new system: dashboard, tasks, habits, focus, analytics, profile, leaderboard, store, add/edit task sheet, login, register, splash, home shell.
- Polish: animated counters on stats, gradient hero banners everywhere (streak, daily challenge, gems wallet, leaderboard league), animated progress rings, polished dark mode, skeleton loaders, smarter responsive navigation, and a brand splash animation.

### What did NOT change
- All HTTP endpoints, JWT auth, request/response shapes — none touched.
- The data model and persistence layer — none touched.
- The honesty / anti-cheat logic (30-second completion nudge) — unchanged. The new `ReflectionDialog` is a pure UI extraction.

### Why this matters for future work
- **Compose, don't reinvent.** New screens should be built from the widgets in `lib/widgets/`. If you need a new visual pattern, add it as a primitive and reference it in the docs.
- **Token discipline.** Colors and radii come from `AppColors` / `AppSpacing`. Avoid hardcoded hex values or ad-hoc gradients outside `app_theme.dart`.
- **Reflection is shared.** Both Dashboard (daily challenge) and Tasks (task completion) call `ReflectionDialog.show(...)`. Don't duplicate that UI in a new place — reuse it.

---

## Table of Contents

1. [What this document is](#1-what-this-document-is)
2. [Project overview & mission](#2-project-overview--mission)
3. [Architecture at a glance](#3-architecture-at-a-glance)
4. [Tech stack](#4-tech-stack)
5. [Repository layout](#5-repository-layout)
6. [Backend deep-dive](#6-backend-deep-dive)
7. [Frontend deep-dive](#7-frontend-deep-dive)
8. [Data model](#8-data-model)
9. [Authentication flow](#9-authentication-flow)
10. [Business rules (the game)](#10-business-rules-the-game)
11. [Endpoints reference](#11-endpoints-reference)
12. [Gotchas & lessons learned](#12-gotchas--lessons-learned)
13. [How to add a feature end-to-end](#13-how-to-add-a-feature-end-to-end)
14. [How to build, run & test](#14-how-to-build-run--test)
15. [Documentation sync rule](#15-documentation-sync-rule)

---

## 1. What this document is

A KT doc captures *how the system actually works* so a new developer can pick it up fast: file map, data flow, business rules, security, and the traps we already hit. It is **not** the user manual and **not** the setup guide — it's the "how does it really work" guide.

---

## 2. Project overview & mission

**Mission:** make people *productive* and give them something to *look forward to* in their life goals. The app turns daily habits, tasks, challenges and focus sessions into a friendly game of XP, gems, streaks and quests — encouraging rather than policing.

**What it is:** a full-stack web/mobile/desktop habit + task tracker.

- **Backend:** Spring Boot REST API + PostgreSQL, JWT auth.
- **Frontend:** Flutter (single codebase → web, Android, iOS, desktop).

---

## 3. Architecture at a glance

```
Flutter (Dart)  ──HTTP JSON + Bearer JWT──▶  Spring Boot API
     │                                          │
     │ FlutterSecureStorage (token)             │ Spring Security (JWT filter)
     │ SharedPreferences (theme, server URL)    ├─ Controllers (thin, HTTP)
     │                                          ├─ Services (business logic)
     │                                          ├─ Repositories (Spring Data JPA)
     │                                          └─ PostgreSQL
```

- **No real "state management" library** — Flutter uses `StatefulWidget` + `ValueNotifier` (`AppSettings.themeMode`). Simple and works.
- **All screens call `ApiService` static methods**; each screen owns its own loading/error state.
- **Auth is stateless JWT** (no server sessions).

---

## 4. Tech stack

| Layer    | Tech |
|----------|------|
| Backend  | Spring Boot 4.0.6, Java 21, Spring Security, JWT (`jjwt`), Lombok, Spring Data JPA/Hibernate, Maven |
| Database | PostgreSQL (`dailyroutine`) — `ddl-auto=create` (auto-schema, dev-only) |
| Frontend | Flutter (Material 3), Dart, `http`, `flutter_secure_storage`, `shared_preferences`, ValueNotifier |
| Frontend base URL | Auto: web/desktop `localhost:8080`, Android emulator `10.0.2.2:8080`, or `--dart-define=API_URL=...`; runtime override in debug builds via gear icon |
| Secrets  | Backend: `.env` file (JWT_SECRET, DB_PASSWORD); excluded from git via `.gitignore` |
| Deploy   | Docker + docker-compose (backend+DB), or plain `mvn spring-boot:run` with a local PostgreSQL |

---

## 5. Repository layout

```
DailyRoutineApp/
├── README.md                 # overview, setup, API, schemas
├── USER_MANUAL.md            # user-facing manual
├── KT_DOCUMENT.md            # this file
├── dailyroutine_Backend/     # Spring Boot
│   ├── Dockerfile            # multi-stage image build (v3)
│   ├── docker-compose.yml    # postgres + app containers (v3)
│   ├── .env                  # secrets (JWT_SECRET, DB_PASSWORD) — NOT in git
│   ├── .env.example          # template for .env
│   └── src/main/java/com/karthick/dailyroutine/
│       ├── DailyroutineApplication.java
│       ├── config/           # SecurityConfig, WebConfig, GlobalExceptionHandler, DataSeeder
│       ├── controller/       # 10 REST controllers
│       ├── dto/              # LoginRequest
│       ├── entity/           # 8 JPA entities (with validation annotations)
│       ├── repository/       # Spring Data repositories
│       ├── security/         # JwtUtil, JwtFilter
│       └── service/          # 8 service classes (business logic)
└── dailyroutine_Frontend/    # Flutter
    └── lib/
        ├── main.dart         # entry + SplashScreen (auto-login, initBaseUrl)
        ├── helpers/          # snackbar_helper.dart (global ScaffoldMessenger key)
        ├── models/           # task, habit, badge, quest, leaderboard
        ├── screens/          # 13 screens
        ├── services/         # api_service.dart (FlutterSecureStorage, runtime URL), app_settings.dart
        ├── theme/            # app_theme.dart (light/dark)
        └── widgets/          # celebration, quote_banner, stat_card, xp_bar, mascot/blaze.dart
```

---

## 6. Backend deep-dive

### 6.1 Layer responsibilities

- **Controllers** — thin HTTP layer. Get the `Principal` (email), resolve the `User`, call a service, return DTO/maps. **Do not put business logic here** (the one exception is the anti-cheat nudge in `TaskController`).
- **Services** — the brain: XP, streaks, quests, badges, leaderboard, challenges, habits, tasks.
- **Repositories** — Spring Data JPA interfaces; derived queries where needed.
- **Entities** — Lombok `@Getter/@Setter`, `@JsonIgnore` on `user` back-references to avoid infinite JSON recursion.

### 6.2 Security (`config/SecurityConfig.java`, `security/`)

- `BCryptPasswordEncoder` (12 rounds) for passwords.
- **Permitted without auth:** `/api/auth/**` and `/api/users/register`.
- **Everything else** requires `Authorization: Bearer <token>`.
- `JwtFilter` skips public paths, parses JWT → sets a Spring `UsernamePasswordAuthenticationToken` with the **email as principal**. Handles expired/malformed/invalid tokens with proper JSON 401 responses. Controllers do `principal.getName()` to get the email.
- `SessionCreationPolicy.STATELESS`; CSRF disabled; CORS restricted to `cors.allowed-origins` env var (default: `http://localhost:3000,http://localhost:8080`).
- **JWT secret** (`jwt.secret`) read from `JWT_SECRET` env var at startup; random UUID fallback if unset (dev only).
- **Input validation** via `@NotBlank`/`@Email`/`@Size` on entity fields + DTO records with Jakarta Validation.
- **Ownership checks** in `HabitController.checkOwnership()` and `DailyChallengeController` (users can only access their own resources).
- **GlobalExceptionHandler** catches validation errors, security exceptions, and unexpected errors with structured JSON responses.
- **User enumeration prevention**: login returns the same "Invalid credentials" error regardless of whether the email exists.

> ⚠️ Note: there is *also* a plain `/api/users/login` that returns the raw token string, and `/api/auth/login` which returns JSON `{token: ...}`. The Flutter app uses **`/api/auth/login`**.

### 6.3 XP & gems engine (`service/XpService.java`)

- `GEMS_PER_XP = 5` → **1 gem per 5 XP** (`amount / 5`).
- `award(user, amount, source)` adds XP + gems to the user and writes an `XpLog` row (source + date).
- Sources used: `"TASK"`, `"CHALLENGE"`, `"HABIT"`, `"FOCUS"`, `"QUEST"`.
- `todayXp`, `todayCount(userId, source)` (used by quest progress), `weeklyXp`, `weeklyRank`.
- **Leaderboard** = weekly XP sum from `XpLog`, ordered desc, rank assigned sequentially.
- **Tier** (lifetime XP): BRONZE <300 · SILVER ≥300 · GOLD ≥800 · SAPPHIRE ≥1600 · RUBY ≥3000 · EMERALD ≥5000 · DIAMOND ≥8000.

### 6.4 Streak engine (`service/StreakService.java`)

`updateStreak(userId)` logic (called when a challenge is completed):
- No previous completion → streak = 1.
- Completed today already → no change.
- Yesterday → `currentStreak + 1`.
- Missed ≥1 day → **if `streakFreezes > 0`, consume one freeze and keep the streak** (sets `freezeUsed=true`); else reset to 1.
- Always updates `longestStreak` and `lastCompletedDate`.

> ⚠️ **Gotcha:** streak only advances via the daily **challenge** completion (`DailyChallengeController`), not via tasks/habits.

### 6.5 Quests (`service/QuestService.java`)

- 4 quests per day, auto-created on first fetch (`ensureQuests`): **TASKS**(3), **HABITS**(2), **XP**(30), **CHALLENGE**(1).
- Progress is derived live from `XpLog` counts (`todayCount` / `todayXp`) — no stored progress.
- `rewardGems = rewardXp / 5`.
- `claim()` guards: own quest, not already claimed, progress ≥ target. Then awards XP (source `"QUEST"`).

### 6.6 Badges (`service/BadgeService.java`)

10 badges, computed **live** on profile fetch (not stored): First Task, Task Rookie(10), Task Master(50), On Fire(3-day), Unstoppable(7-day), Legendary(30-day), Rising Star(lvl5), Superstar(lvl10), Habit Builder, Consistent(10 check-ins).

### 6.7 Anti-cheat & honesty

- **Nudge:** a task cannot be completed within **30 seconds** of creation (`TaskController`, `MIN_REAL_WORK = Duration.ofSeconds(30)`) → returns HTTP **409** with a friendly message. The Flutter `completeTask` maps 409 → snackbar.
- **Honesty moment:** completing a **challenge** or **task** can carry a one-line reflection:
  - Challenge: `PUT /api/challenges/{id}/complete` body `{"reflection": "..."}` → stored on `UserDailyChallenge.reflection`.
  - Task: `PUT /api/tasks/{id}/complete` body `{"completionNote": "..."}` → stored on `Task.completionNote`.
  - These notes are private and surface in **Profile → Recent Wins** (last 14 days) — see `UserController.getProfile` which merges challenge reflections + task notes, sorted by date desc.

### 6.8 Challenges & seeding

- `DataSeeder` seeds 12 daily challenges only if the table is empty.
- `DailyChallengeService.assignDailyChallenge` picks/creates today's `UserDailyChallenge` per user.
- Completing → +20 XP (source `"CHALLENGE"`), streak update, optional reflection.

---

## 7. Frontend deep-dive

### 7.1 Entry & navigation

- `main.dart`: `ApiService.initBaseUrl()` (reads stored server URL from SharedPreferences), then `AppSettings.load()` (theme), then `SplashScreen` reads token from `FlutterSecureStorage` → **validates it via `ApiService.validateToken()` (v3)** → routes to `HomeShell` (valid token) or `LoginScreen` (none/expired). Uses a 500ms fade `PageRouteBuilder`.
- `home_shell.dart`: responsive shell. **≥900px wide → `NavigationRail` with all 8 tabs**; otherwise a **bottom nav with 5** (Home, Tasks, Habits, Focus, Profile). Tabs live in an **`IndexedStack`** (state preserved across tab switches). Screens get `GlobalKey`s so the shell can trigger reloads (`loadAll()`, `loadProfile()`, `load()`) when selected. **Listens to `ApiService.sessionExpired` (v3)** and auto-navigates to Login when the token dies mid-session. Uses `ScaffoldMessenger(key: rootScaffoldKey)` for global snackbar display.

Tab indexes: `0 Home, 1 Tasks, 2 Habits, 3 Focus, 4 Analytics, 5 Profile, 6 Leaderboard, 7 Store`.

### 7.2 API service (`services/api_service.dart`)

- **All** backend calls go through static methods here. `_authHeaders()` attaches `Bearer <token>`.
- Adaptive `baseUrl` (see tech stack). `initBaseUrl()` reads stored URL from SharedPreferences at startup. `setBaseUrl(String url)` overrides it at runtime (persisted).
- **Token stored in `FlutterSecureStorage`** (Android Keystore / iOS Keychain) — not SharedPreferences. Public `token` getter for reading.
- **Every authenticated request goes through `_send(...)`** (v3): on HTTP **401** it removes the stored token and sets `ApiService.sessionExpired = true`. Screens get their safe defaults (empty list / null / false); the shell reacts to the notifier and bounces to Login.
- `completeTask(id, {note})` sends `{"completionNote": note}` and maps **409 → `{success:false, message}`** so the UI shows the nudge snackbar.
- `validateToken()` (v3) — used by the splash screen to reject a stale token at startup.
- Everything wrapped in try/catch → returns safe defaults (empty list / null / false) instead of throwing.

### 7.2.1 Snackbar helper (`helpers/snackbar_helper.dart`)

- `rootScaffoldKey` — a `GlobalKey<ScaffoldMessengerState>` used by `HomeShell`'s `ScaffoldMessenger`.
- `showAppSnackBar(context, message, {backgroundColor, behavior, duration})` — calls `ScaffoldMessenger.of(rootScaffoldKey.currentContext!).showSnackBar(...)`. Callers pass `Colors.redAccent` for errors or `AppColors.success` for success via the `backgroundColor` param. All screens use this instead of the raw `ScaffoldMessenger.of(context)`.

### 7.3 Models

`Task` (has `completionNote`), `Habit`, `Badge`, `DailyQuest`, leaderboard models — each with `fromJson` and `copyWith`. **When you add a backend field, update the model here.**

### 7.4 Theme (`theme/app_theme.dart`)

`AppTheme.light()` / `AppTheme.dark()` with explicit design tokens:

- **`AppColors`** — brand seed (`primary`, `secondary`, `tertiary`), status (`success`, `warning`, `danger`, `info`), streak palette (`streakOrange`, `streakAmber`), neutrals (`lightBg`, `darkBg`, `lightCard`, `darkCard`), and a handful of named gradients (`primaryGradient`, `sunsetGradient`, `successGradient`, `oceanGradient`, `glassOverlay`).
- **`AppSpacing`** — `xs` → `xxl`, radius scale (`radiusS` → `radiusXL`, plus `radiusPill`), and motion durations (`fast`, `medium`, `slow`).
- **Material 3** — `useMaterial3: true`, full component themes (app bar, card, navigation bar, navigation rail, input, elevated/filled/outlined/text buttons, FAB, snackbar, dialog, divider, chip, list tile, switch, progress indicator, tooltip, page transitions).

`AppSettings.themeMode` (ValueNotifier) drives `MaterialApp.themeMode` via `ValueListenableBuilder`.

### 7.5 Reusable widgets

Compose new screens from these primitives — they exist so the visual language stays consistent:

- **`glass_card.dart`** — `GlassCard` (tinted/gradient surface with optional hero shadow) and `InsetTile` (sub-surface inside a hero card).
- **`gradient_pill.dart`** — `GradientPill` (gradient fill) and `GradientPill.tonal` (soft tinted chip).
- **`section_header.dart`** — `SectionHeader` with title, subtitle, icon bubble, and trailing widget.
- **`empty_state.dart`** — `EmptyState` (emoji/illustration + title + message + CTA) and `SkeletonTile` (shimmering loader).
- **`animated_counter.dart`** — `AnimatedCounter` (tweened numeric) and `ProgressRing` (animated radial ring with gradient fill).
- **`week_strip.dart`** — `WeekStrip` — 7-day habit indicator with today highlight.
- **`reflection_dialog.dart`** — shared honesty-moment dialog used by both Dashboard (daily challenge) and Tasks (task completion).
- **`celebration.dart`** — full-screen confetti-style celebration dialog.
- **`quote_banner.dart`** — daily motivational quote with decorative quote-mark watermark.
- **`stat_card.dart`** — stat card with animated counter and tinted icon bubble.
- **`xp_bar.dart`** — gradient level/XP hero card with animated progress and percent label.
- **`mascot/blaze.dart`** — `BlazeMascot` CustomPainter flame spirit with 7 mood states (`BlazeMood`: idle, happy, celebrating, encouraging, sleepy, welcome, worried). Animated flame tips, blinking, sparkles on celebration. Used on splash, login brand panel, dashboard greeting, registration success dialog.

### 7.6 Screens → data mapping

| Screen | Loads from |
|--------|-----------|
| Dashboard | challenges/today, streak, users/profile, quests/today |
| Tasks | tasks (+ stats) |
| Habits | habits (+ weekly strip) |
| Focus | self-contained timer → awards XP via `PUT /api/users/xp` |
| Analytics | analytics/weekly |
| Profile | users/profile, badges, recentWins |
| Leaderboard | leaderboard |
| Store | users/profile (gems) → avatar/streak-freeze actions |

---

## 8. Data model

| Table | Key fields | Notes |
|-------|-----------|-------|
| `users` | id, name, email, password (BCrypt), xp, gems, xp_goal, streak_freezes, avatar | |
| `tasks` | id, user_id, title, description, category, priority, completed, completed_at, created_at, **completion_note** | `created_at` drives anti-cheat |
| `habits` | id, user_id, name, icon | + `habit_check_ins` (element collection of dates) |
| `streaks` | id, user_id, current_streak, longest_streak, last_completed_date, freeze_used | one per user |
| `daily_challenges` | id, title, description, difficulty, xp_reward | seeded |
| `user_daily_challenges` | id, user_id, challenge_id, completed, date, **reflection** | per user per day |
| `daily_quests` | id, user_id, type, title, target, reward_xp, reward_gems, quest_date, claimed | generated per day |
| `xp_logs` | id, user_id, amount, source, log_date, created_at | source of truth for XP/leaderboard/quests |

> `ddl-auto=create` recreates tables on each restart — fine for dev; for prod, introduce Flyway/Liquibase. Docker DB secrets are in `.env` file (excluded from git).

---

## 9. Authentication flow

1. User registers → `POST /api/users/register` → `UserService.registerUser` (BCrypt-encodes password, creates Streak row).
2. Login → `POST /api/auth/login` → returns `{token}` (JWT, subject = email, **~1h expiry**).
3. App stores token in `FlutterSecureStorage` (Android Keystore / iOS Keychain).
4. Every API call sends `Authorization: Bearer <token>` (through `_send`, v3).
5. `JwtFilter` validates token → sets principal = email.
6. Controllers resolve the real user via `userRepository.findByEmail(principal.getName())`.
7. **On expiry (v3):** backend returns 401 → `_send` clears the token + fires `sessionExpired` → `HomeShell` redirects to Login. Startup: `validateToken()` sends a probe request; expired tokens go to Login instead of a broken Home.
8. **Runtime URL config:** debug builds show a gear icon on the login screen to change the server URL (stored in SharedPreferences as `api_base_url`). `ApiService.initBaseUrl()` reads this at startup.

---

## 10. Business rules (the game)

| Action | XP | Gems |
|--------|----|------|
| Complete task | +10 | +2 |
| Complete daily challenge | +20 | +2 |
| Habit check-in | +5 | +1 |
| Focus session (25 min) | +15 | +3 |
| Claim quest | quest.rewardXp | rewardXp/5 |

- Level = `xp / 100 + 1`.
- Gems = `xpDelta / 5` per award (not cumulative-balance math).
- Daily XP goal clamp: 5–200 (`PUT /api/users/xp-goal`).
- Streak freeze cost: **20 gems** (`POST /api/users/streak-freeze`).
- Quest progress is **recomputed** from `XpLog`, never stored.

---

## 11. Endpoints reference

| Method | Path | Auth | Purpose |
|--------|------|------|---------|
| POST | `/api/auth/login` | — | Login → `{token}` |
| POST | `/api/users/register` | — | Register user |
| GET | `/api/users/profile` | ✅ | Stats, XP, gems, badges, recentWins |
| PUT | `/api/users/xp` | ✅ | Award XP (body `{amount}`) — used by focus timer |
| PUT | `/api/users/xp-goal` | ✅ | Set goal (body `{goal}`) |
| PUT | `/api/users/avatar` | ✅ | Set avatar (body `{avatar}`) |
| POST | `/api/users/streak-freeze` | ✅ | Buy freeze (20 gems) |
| GET/POST/PUT/DELETE | `/api/tasks[/{id}][/complete][/stats]` | ✅ | Task CRUD + complete (+nudge, +note) |
| GET/POST/PUT/DELETE | `/api/habits[/{id}][/checkin]` | ✅ | Habit CRUD + check-in |
| GET | `/api/challenges/today` | ✅ | Today's challenge |
| PUT | `/api/challenges/{id}/complete` | ✅ | Complete (+reflection, streak) |
| GET | `/api/quests/today` | ✅ | Today's quests + progress |
| POST | `/api/quests/{id}/claim` | ✅ | Claim quest reward |
| GET | `/api/leaderboard` | ✅ | Weekly ranking + my tier |
| GET | `/api/streak` / POST `/api/streak/update` | ✅ | Streak read / update |
| GET | `/api/analytics/weekly` | ✅ | 7-day chart data |

---

## 12. Gotchas & lessons learned

1. **FAB hero-tag collision (web crash):** two `FloatingActionButton`s on different tabs shared the default hero tag → app crashed at startup with "multiple heroes share the same tag". **Fix:** give each a unique `heroTag` (`tasks_fab`, `habits_fab`).
2. **Gradient login crash:** the login screen's gradient `Container` must not overflow; keep `SafeArea`/scrollable layout. Render-test on web after theme changes.
3. **JWT principal = email:** always `findByEmail(principal.getName())` — never trust a numeric id from the client.
4. **JSON quoting when curling from PowerShell:** inline `-d "{...}"` gets mangled by PowerShell → use `--data "@file.json"` or the Write tool. Backend returns 400 "JSON parse error" otherwise (looks like an app bug — it isn't).
5. **`Invoke-WebRequest` is unusable in non-interactive shells** (it prompts). Use `curl.exe`.
6. **Quest/XP math is derived from `XpLog`:** don't try to "store progress" — recompute.
7. **Streak only advances on challenge completion** — tasks/habits don't touch `updateStreak`. Intentional, but easy to forget.
8. **`ddl-auto=create`** is dev-only. Tables are recreated on each restart; data is lost. For production, add migrations (Flyway/Liquibase) and set to `validate`.
9. **Reflection/note fields are optional** — the UI always offers Skip, and empty bodies (`{}`) must not crash controllers (use `@RequestBody(required=false)`).
10. **Windows dev:** kill leftover listeners on 8080 before restarting (`Get-NetTCPConnection -LocalPort 8080`), and kill `flutter_tools` dart processes after aborted `flutter run`.
11. **JWT expires after 1 hour and the app never refreshed it → "everything silently broken"** (home renders, but profile/tasks/add all fail). **Fix (v3):** all requests go through `_send` which detects 401, clears the token, and fires `ApiService.sessionExpired`; `HomeShell` redirects to Login; the splash screen probes the token at startup. Rebuild the app after any change to this logic.
12. **Phone can't reach the backend?** Check, in order: (1) phone is on the **same WiFi** as the PC (not mobile data), (2) the PC is on and `docker compose ps` shows `dailyroutine-app` running, (3) the APK was built with `--dart-define=API_URL=http://<PC-LAN-IP>:8080` (a debug/emulator APK points to `10.0.2.2` and won't work on a phone), (4) `http://<PC-LAN-IP>:8080` opens in the phone's browser — if not, the router's **client/AP isolation** is blocking device-to-device traffic.
13. **Emulator LMK kills the app after ~5s:** the default AVD has only 2 GB RAM; a debug APK (~290 MB RSS) gets force-killed by Android's low-memory killer ("min watermark is breached"). **Fix:** raise `hw.ramSize` in the AVD's `config.ini` (e.g. 4096) and restart the emulator, or run a release build.
14. **Port 8080 already bound?** A stale Spring Boot instance (from the IDE or an earlier `mvn spring-boot:run`) holds it. Kill the `java` PID from `netstat -ano | findstr ":8080"` before `docker compose up`. The Docker container binds `0.0.0.0:8080`, so it must be free on the host.
15. **Docker Desktop firewall:** Docker's own "Docker Desktop Backend" allow-rule is program-scoped and Public-profile-only. If the phone browser can't reach the PC but the PC itself can, add an inbound allow rule for TCP 8080 (or check router client isolation) — `netsh advfirewall firewall add rule name="dailyroutine" dir=in action=allow protocol=TCP localport=8080` (admin).
16. **Java records vs Lombok entities:** When you change an entity to a `record` (e.g. `HabitDto`), use canonical accessors (`body.name()`) not getters (`body.getName()`). Records don't generate getters. This was missed in the v4 security refactor and caused a Docker build failure.
17. **Docker secrets:** The `.env` file in `dailyroutine_Backend/` contains `JWT_SECRET` and `POSTGRES_PASSWORD`. It is excluded from git. Never commit it. Use `.env.example` as a template. To rotate secrets: edit `.env`, then `docker compose down -v && docker compose up -d`.
18. **Token storage migration (v4):** Tokens moved from `SharedPreferences` to `FlutterSecureStorage`. If you upgrade the app on a phone, old tokens in SharedPreferences won't be read. Users need to re-login once after the update.
19. **Runtime server URL (debug builds only):** The gear icon on the login screen lets you change the server URL without rebuilding. Stored in SharedPreferences as `api_base_url`. Release builds don't show the gear icon. To enable it in release builds, remove the `kDebugMode` guard in `login_screen.dart`.
20. **`show-sql=false` in production config:** SQL queries are not logged by default. To debug queries, temporarily set `spring.jpa.show-sql=true` in `application.properties` or add `logging.level.org.hibernate.SQL=DEBUG` to the env.
21. **Registration success dialog (v4.1):** `RegisterScreen._showSuccessDialog()` uses `barrierDismissible: false` and pops both the dialog and the register screen via `Navigator.pop()` twice. If you add more navigation layers, adjust the pop count accordingly.
22. **`initBaseUrl()` priority (v4.1):** Compile-time `API_URL` always wins over stored SharedPreferences. If you need runtime override to take precedence (e.g. testing), remove the `if (compileTimeUrl.isNotEmpty)` block in `api_service.dart`.

---

## 13. How to add a feature end-to-end

Example: *"Add a 'notes' field to habits."*

1. **Backend entity** `Habit.java` → add `private String notes;` (Lombok generates accessors; column auto-created).
2. **Service** `HabitService` → read/write it in update.
3. **Controller** → pass through in request body (it's already `@RequestBody Habit`).
4. **Frontend model** `habit_model.dart` → add field + `fromJson` + `copyWith`.
5. **Screen** → form field + display.
6. **API service** → include field in the JSON payload.
7. **Verify:** `mvn -q compile`, `flutter analyze`, `flutter build web`; live smoke test with curl files (register → login → exercise the endpoint).
8. **Docs:** update `USER_MANUAL.md` (users) + `README.md` (devs) + this KT doc if architecture changed.

---

## 14. How to build, run & test

```bash
# Backend — Docker (recommended, v4)
cd dailyroutine_Backend
cp .env.example .env        # set JWT_SECRET, POSTGRES_PASSWORD
docker compose up -d --build     # http://localhost:8080
docker compose logs -f app       # follow logs
docker compose down              # stop (DB data persists in named volume)
docker compose down -v           # stop AND delete DB data (fresh start)

# Backend — plain Maven (needs local PostgreSQL on 5432)
# Set JWT_SECRET env var: $env:JWT_SECRET="your-secret-here"
mvn clean install
mvn spring-boot:run              # http://localhost:8080

# Frontend (web)
cd dailyroutine_Frontend
flutter pub get
flutter run -d chrome
flutter build web

# Frontend (Android phone APK, v4)
flutter build apk --release --dart-define=API_URL=http://<PC-LAN-IP>:8080

# Static checks
flutter analyze
```

**Smoke-test playbook (live server):**
1. Ensure port 8080 is free (kill stale `java`/listener on 8080 first — gotcha #14).
2. `curl -s --data "@register.json" POST /api/users/register` (email unique per run). Use `Invoke-WebRequest` for PowerShell but note the JSON quoting gotcha (#4).
3. Login → capture token → call profile/xp/quests/leaderboard with `Authorization: Bearer <token>`.
4. Tasks: create → immediate complete expects **409 nudge** → wait 30s → complete with `completionNote` → confirm note in profile `recentWins`.
5. **Expired-token test (v3):** log in, note the token, wait for expiry (or fake it), then call any authed endpoint → expect 401 → app should clear the token and land on Login on next interaction.
6. **Ownership test (v4):** create a habit as user A, then try to access it with user B's token → expect 403/404.
7. Kill the 8080 listener + leftover dart/java processes when done.

---

## 15. Documentation sync rule

| File | Audience | When to update |
|------|----------|----------------|
| `README.md` | developers | setup, API, endpoints, schemas, key fixes |
| `USER_MANUAL.md` | end users | any feature/rule/UI change |
| `KT_DOCUMENT.md` | onboarding devs | architecture, flow, gotchas changes |

**Every code change that touches behavior → update the user manual; every structural/API change → update README; anything architectural or new gotcha → update this KT doc.**

### 15.1 Adding a UI feature (v2 conventions)

1. Look first in `lib/widgets/` — does a primitive already cover this? If yes, compose it.
2. If you need a new visual pattern, add it as a primitive in `lib/widgets/` with explicit tokens from `AppColors` / `AppSpacing`. Do **not** introduce new raw hex colors or ad-hoc gradients in screens.
3. Update `USER_MANUAL.md` (user-visible change) and `README.md` (if the file map / API / schemas shift) alongside the code change.
4. Re-run `flutter analyze` before committing.
