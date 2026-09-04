# Daily Routine App 🚀

A full-stack **task tracker + habit builder** that runs on **web, Android, iOS, and desktop** — built with **Spring Boot** backend and **Flutter** frontend.

> 📗 **User manual:** see [USER_MANUAL.md](USER_MANUAL.md) for the full feature walkthrough, gamification rules, and how-to guide. Keep both docs in sync whenever the app changes.

## 🎨 What's new in v4.1 — UI Compaction & Success Dialog (2026-08-24)

A visual polish pass that reduces wasted vertical space across all screens and adds a registration success dialog.

- **Compact login & register screens** — header padding, mascot size, field spacing, and button heights all reduced. Login now fits entirely on screen without scrolling (~350px saved).
- **Registration success dialog** — "Account Created!" dialog with BlazeMascot (happy mood), welcome message, and "Go to Login" button. Replaces the old snackbar + auto-pop flow.
- **Dashboard compaction** — section gaps (18→12px, 24→16px), streak/goal/challenge/quest cards all use tighter padding and smaller text. More content visible at a glance.
- **Blaze mascot** (`lib/widgets/mascot/blaze.dart`) — animated CustomPainter flame spirit with 7 mood states. Used on splash, login, dashboard greeting, and registration success dialog.
- **`initBaseUrl()` priority fix** — compile-time `--dart-define=API_URL` now always overrides stored SharedPreferences, preventing stale-URL bugs on in-place APK updates.

## 🐳 What's new in v4 — Security audit & hardening (2026-08-20)

A comprehensive security audit (56 issues found) with fixes for every critical and high-severity item.

- **Backend secrets externalized** — JWT secret and DB password moved to `.env` file (excluded from git). No more hardcoded secrets in `application.properties`.
- **JWT handling hardened** — `JwtFilter` now gracefully handles expired/malformed/invalid tokens with proper JSON 401 responses instead of swallowing errors.
- **Input validation** — Jakarta `@NotBlank`/`@Email`/`@Size` on entity fields; DTO records with validation; `GlobalExceptionHandler` for structured error responses.
- **Ownership checks** — `HabitController` and `DailyChallengeController` verify the requesting user owns the resource. Users can no longer access/modify other users' habits or challenges.
- **User enumeration prevention** — login returns the same "Invalid credentials" error whether the email exists or not.
- **CORS restricted** — allowed origins now configurable via `CORS_ORIGINS` env var (default: `localhost:3000,localhost:8080`).
- **Token storage migrated** — Flutter app stores JWT in `FlutterSecureStorage` (Android Keystore / iOS Keychain) instead of `SharedPreferences`.
- **Runtime server config** — debug builds show a gear icon on the login screen to change the server URL without rebuilding (useful when your LAN IP changes).
- **Snackbar overlap fix** — global `ScaffoldMessenger` key prevents stacking snackbars.
- **Docker security** — PostgreSQL port no longer exposed to host; all secrets from `.env`.

## 🐳 What's new in v3 — Docker deploy & session expiry fix (2026-08-16)

- **Run the backend in Docker** — `dailyroutine_Backend/Dockerfile` + `docker-compose.yml` start PostgreSQL + the app together; no local Java/Postgres needed.
- **Install on a physical phone** — build with `flutter build apk --release --dart-define=API_URL=http://<PC-LAN-IP>:8080`; the phone talks to the backend on your PC over the same WiFi (no cloud hosting).
- **Session expiry fix** — the JWT lasts 1 hour and the app never refreshed it, so everything silently broke after expiry. Now every request goes through `_send`, which detects **401**, clears the token, and auto-redirects to Login (`ApiService.sessionExpired` + `HomeShell` listener). The splash screen also validates the token at startup.
- **`INTERNET` permission added** to the main `AndroidManifest.xml` so release APKs work.

## ✨ What's new in v2 — UI Revamp

A full visual refresh that ships a real design system instead of ad-hoc styles.

| | |
|---|---|
| 🎨 **Material 3 design system** | Unified color tokens, typography scale, spacing & motion in `lib/theme/app_theme.dart` — every screen now speaks the same visual language. |
| 🪟 **Glass cards & gradient pills** | Reusable `GlassCard`, `GradientPill`, `WeekStrip`, `SectionHeader`, `EmptyState`, `SkeletonTile`, `AnimatedCounter`, `ProgressRing` in `lib/widgets/`. |
| 🌅 **Hero banners** | Dashboard streak, daily challenge, XP bar, and store wallet are gradient hero cards with soft shadows — not flat rectangles. |
| 🎯 **Progress rings everywhere** | Daily XP goal, habit progress, and analytics cards all use animated `ProgressRing` with gradient fills. |
| 💎 **Animated counters** | XP, streak, gems, and stat values tween smoothly into place when data loads. |
| ⚡ **Skeleton loaders** | Dashboard, Tasks, and Habits show shimmering placeholders during fetch instead of a single spinner. |
| 🌗 **Polished dark mode** | Every screen, widget, and gradient tuned for dark surfaces — no washed-out text or invisible borders. |
| 🪄 **Honesty moment v2** | The *"What did you actually do?"* dialog now uses a shared `ReflectionDialog` so Dashboard and Tasks look and feel the same. |
| 🏠 **Brand splash** | Animated icon-scale + slide-up wordmark on a gradient with floating glow blobs. |
| 🧭 **Smart navigation** | `NavigationBar` on phones with proper Material 3 indicator; on web/desktop a wide-label `NavigationRail` plus an `AnimatedSwitcher` between tabs. |
| 🏅 **Leaderboard polish** | Podium medals are gradient-filled with shadows; league banner is a full-bleed hero card; "you" row is tinted with the primary color. |
| 🛒 **Rewards store** | Gems wallet, streak freeze, and "coming soon" teasers are now tiered gradient cards. |
| ⏱ **Focus timer 2.0** | Mode-aware gradient ring with glow, big numeric display, sessions/minutes counters, and gradient CTA. |
| 📊 **Analytics refresh** | Stacked bar chart (tasks vs habits), today highlight, gradient avatars, and tonal stat cards. |

### Most-complicated user flows we rebuilt

These were the highest-friction paths — the ones where the original UI felt the most cramped or inconsistent.

1. **Daily honest completion** (task + daily challenge) — single shared `ReflectionDialog` keeps the wording, layout and visuals identical.
2. **Add/Edit task sheet** — sticky drag handle, gradient header, category & priority pickers, soft-CTA with busy spinner.
3. **Daily XP goal & daily challenge** — animated `ProgressRing`, hero gradient card, motivational copy.
4. **Streak & quest claiming** — live progress bars, gradient quest icons that turn green when done.
5. **Profile & avatar picker** — gradient hero with tap-to-edit avatar, glass wallet card, glow badges, recent-wins feed.
6. **Leaderboard standings** — your row is tinted, top 3 get podium medals with shadows, league tier has its own hero banner.
7. **Responsive navigation** — switches between bottom `NavigationBar` and wide-label rail based on screen width.

## Features

### 🎨 Creative UI
- **Material 3 design system** with unified tokens, gradients, glass surfaces, and motion
- **Dark mode / Light mode** toggle (saved per device, applied app-wide)
- **Fully responsive layout** — bottom navigation on phones, navigation rail on web/desktop, `AnimatedSwitcher` between tabs
- **Animated splash** with gradient brand panel, glow blobs and a scale-in icon

### ✅ Core Features
- **User Authentication** — register & login with JWT tokens, BCrypt password hashing, secure token storage (FlutterSecureStorage)
- **Task Management** — create, edit, complete, delete tasks with undo, per-user isolation, ownership checks
- **Task Categories & Priority** — Personal / Work / Health / Learning / Finance / General, plus High / Medium / Normal / Low priority tags with color coding
- **Daily Challenges** — random challenge each day, auto-seeded on first run, ownership-protected
- **Streak System** — current & longest streaks, automatic tracking
- **Honest Completion** — when you finish a task or challenge, a gentle prompt asks *"What did you actually do?"* via a shared `ReflectionDialog`; your one-line reflections become a private **Recent Wins** log on your profile
- **Input Validation** — Jakarta `@NotBlank`/`@Email`/`@Size` on all user-facing fields, clear error messages
- **Session Management** — auto-redirects on 401, token validated at startup

### 🎮 Gamification (NEW)
- **XP & Levels** — earn 10 XP per task, 20 XP per challenge, 5 XP per habit check-in, 15 XP per focus session
- **Achievement Badges** — 10 unlockable badges (streaks, levels, habits, tasks) shown as glow cards
- **Gems 💎** — earn gems alongside XP, animated counter on dashboard, spend them in the rewards store
- **Daily Quests** — fresh Duolingo-style quests each day with animated progress bars and claim button
- **Streak Freeze 🔒** — protect your streak for a day (costs 20 gems)
- **Daily XP Goal** — set a daily XP target, animated progress ring on the dashboard
- **Emoji Avatars** — pick a profile avatar in a 6×4 picker

### 🏆 Social & Rewards (NEW)
- **Leaderboard & Leagues** — rank against all users by weekly XP, league tiers (Bronze → Diamond) as gradient hero banners
- **Rewards Store** — gradient gems wallet + streak freeze card + "coming soon" tease

### 🏗️ Productivity Tools (NEW)
- **Habit Tracker** — recurring habits with daily check-ins and a 7-day `WeekStrip` widget
- **Pomodoro Focus Timer** — 25-minute focus sessions with gradient ring, sessions/minutes stats, and break mode
- **Analytics Dashboard** — stacked weekly bar chart (tasks vs habits), best-day highlight, today pill
- **Daily Quote Banner** — motivational quote that changes every day with a decorative quote-mark

## 📚 Documentation

| Doc | Purpose |
|-----|---------|
| [`README.md`](README.md) | Project overview, setup, API, schemas |
| [`USER_MANUAL.md`](USER_MANUAL.md) | End-user guide: screens, gamification rules, honesty philosophy |

**Rule:** every time the app is updated (new feature, changed rule, new screen), update **both** docs — the manual for users, the README for developers.

## Tech Stack

### Backend
- **Framework**: Spring Boot 4.0.6
- **Language**: Java 21
- **Database**: PostgreSQL
- **Security**: Spring Security + JWT (JSON Web Tokens)
- **Password Encoding**: BCrypt (12 rounds)
- **ORM**: JPA/Hibernate
- **Build Tool**: Maven
- **Secrets**: Environment variables via `.env` file (JWT_SECRET, DB_PASSWORD)

### Frontend
- **Framework**: Flutter (web + mobile + desktop)
- **Language**: Dart
- **State Management**: StatefulWidget + ValueNotifier
- **HTTP Client**: http package
- **Secure Storage**: FlutterSecureStorage (JWT tokens)
- **Local Storage**: SharedPreferences (theme, server URL)
- **Material Design 3**: Flutter Material package

## Project Structure

```
DailyRoutineApp/
├── dailyroutine_Backend/          # Spring Boot Backend
│   ├── Dockerfile                 # Multi-stage image build
│   ├── docker-compose.yml         # PostgreSQL + app containers
│   ├── .env                       # Secrets (JWT_SECRET, DB_PASSWORD) — NOT in git
│   ├── .env.example               # Template for .env
│   ├── src/main/java/...
│   │   ├── controller/            # REST API controllers
│   │   ├── entity/                # JPA entities (with validation annotations)
│   │   ├── service/               # Business logic
│   │   ├── repository/            # Data access layer
│   │   ├── security/              # JWT & Security config
│   │   ├── config/                # CORS, GlobalExceptionHandler, data seeding
│   │   └── dto/                   # Data transfer objects
│   ├── src/main/resources/
│   │   └── application.properties  # Database & server config (secrets from env)
│   └── pom.xml                    # Maven dependencies
│
└── dailyroutine_Frontend/         # Flutter Frontend (web + mobile + desktop)
    ├── lib/
    │   ├── main.dart              # App entry point + animated splash
    │   ├── helpers/               # snackbar_helper.dart (global ScaffoldMessenger)
    │   ├── theme/                 # Material 3 design system (tokens, gradients, motion)
    │   ├── models/                # Task, Habit, Badge, Quest, Leaderboard models
    │   ├── services/              # API client (FlutterSecureStorage, runtime URL), settings
    │   ├── screens/               # All UI screens (v2 visual refresh)
    │   │   ├── home_shell.dart    # Responsive nav (rail on web / nav bar on mobile)
    │   │   ├── login_screen.dart  # + server config gear icon (debug builds)
    │   │   ├── register_screen.dart
    │   │   ├── dashboard_screen.dart   # Home: hero streak, gradient ring, challenge, quests, XP
    │   │   ├── tasks_screen.dart       # Tasks with categories, priority, progress hero
    │   │   ├── habits_screen.dart      # Habit tracker with WeekStrip & gradient ring
    │   │   ├── focus_screen.dart       # Pomodoro timer w/ gradient ring + stats
    │   │   ├── analytics_screen.dart   # Stacked weekly charts
    │   │   ├── leaderboard_screen.dart # League hero + podium + standings
    │   │   ├── store_screen.dart       # Gems wallet + streak freeze
    │   │   ├── profile_screen.dart     # Hero card, badges grid, recent wins
    │   │   └── add_edit_task_sheet.dart
    │   └── widgets/               # Reusable design system primitives
    │       ├── glass_card.dart
    │       ├── gradient_pill.dart
    │       ├── section_header.dart
    │       ├── empty_state.dart        # + SkeletonTile
    │       ├── animated_counter.dart   # + ProgressRing
    │       ├── week_strip.dart
    │       ├── xp_bar.dart
    │       ├── stat_card.dart
    │       ├── quote_banner.dart
    │       ├── celebration.dart        # Confetti overlay
    │       ├── reflection_dialog.dart  # Shared honesty-moment dialog
    │       └── mascot/
    │           └── blaze.dart          # Animated flame mascot (7 moods)
    ├── pubspec.yaml               # Flutter dependencies
    └── android/ios/web/...        # Platform configs
```

## Prerequisites

### Backend
- Java 21 or higher
- Maven 3.6+
- PostgreSQL 12 or higher (or Docker)
- Spring Boot 4.0.6

### Frontend
- Flutter SDK 3.0+
- Dart SDK (included with Flutter)
- Android Studio or Xcode (for emulator)

### Secrets (v4)
- Create `dailyroutine_Backend/.env` from `.env.example` and set your own `JWT_SECRET` and `POSTGRES_PASSWORD`
- Never commit `.env` to git — it's excluded via `.gitignore`

## Installation & Setup

### Backend Setup

#### Option A — Docker (recommended, v3+)
```bash
cd dailyroutine_Backend
cp .env.example .env        # set JWT_SECRET and POSTGRES_PASSWORD
docker compose up -d --build     # starts postgres + app; backend on http://localhost:8080
docker compose logs -f app       # follow app logs
docker compose down              # stop (DB data persists in the named volume)
docker compose down -v           # stop AND delete DB data (fresh start)
```

#### Option B — Plain Maven (needs local PostgreSQL)

1. **Install PostgreSQL** (if not already installed)
   ```bash
   # Windows (using Chocolatey):
   choco install postgresql
   
   # macOS (using Homebrew):
   brew install postgresql
   
   # Linux (Ubuntu/Debian):
   sudo apt-get install postgresql postgresql-contrib
   ```

2. **Create Database**
   ```bash
   # Connect to PostgreSQL
   psql -U postgres
   
   # Create database
   CREATE DATABASE dailyroutine;
   
   # Exit
   \q
   ```

3. **Configure Backend**
   - Navigate to backend directory: `cd dailyroutine_Backend`
   - Copy `.env.example` to `.env` and set your secrets:
     ```bash
     JWT_SECRET=your-random-secret-here
     POSTGRES_PASSWORD=your-db-password
     ```
   - Update `src/main/resources/application.properties`:
     ```properties
     spring.datasource.url=jdbc:postgresql://localhost:5432/dailyroutine
     spring.datasource.username=postgres
     spring.datasource.password=${POSTGRES_PASSWORD}
     jwt.secret=${JWT_SECRET}
     server.port=8080
     ```

4. **Build & Run Backend**
   ```bash
   cd dailyroutine_Backend
   mvn clean install
   mvn spring-boot:run
   ```
   Backend will start on `http://localhost:8080`

### Frontend Setup

1. **Install Flutter**
   ```bash
   # Download from: https://flutter.dev/docs/get-started/install
   flutter --version
   ```

2. **Navigate to Frontend**
   ```bash
   cd dailyroutine_Frontend
   flutter pub get
   ```

3. **Update API Base URL** (if needed)
   - The app **auto-detects** the backend address:
     - Android emulator → `http://10.0.2.2:8080` (automatic)
     - Web / desktop / iOS simulator → `http://localhost:8080` (automatic)
     - **Physical device** → override with your machine's LAN IP:
       ```bash
       flutter build apk --release --dart-define=API_URL=http://192.168.0.6:8080
       ```
   - Manual override is available in `lib/services/api_service.dart`.

4. **Run Frontend** (pick your platform)
   ```bash
   # Web (works in any browser)
   flutter run -d chrome

   # Android emulator
   flutter run

   # Physical phone (v3): install app-release.apk on the phone; the phone
   # and PC must be on the same WiFi and the backend must be running.
   flutter install -d <device-id> --dart-define=API_URL=http://<PC-LAN-IP>:8080

   # iOS
   flutter run -d ios

   # Desktop (Windows/macOS/Linux)
   flutter run -d windows
   ```

> **Note for web**: CORS is restricted to configurable origins (set via `CORS_ORIGINS` env var, default: `localhost:3000,localhost:8080`). The web app can talk to the API at `http://localhost:8080` with zero extra config.
> Make sure the backend is running on the same machine.

## Running the App on Web

1. Start the backend: `mvn spring-boot:run` (from `dailyroutine_Backend`)
2. Start the web frontend: `flutter run -d chrome` (from `dailyroutine_Frontend`)
3. Build a static web deployment:
   ```bash
   flutter build web
   ```
   The output goes to `build/web/`. Serve it with any static server
   (e.g. `python -m http.server 3000 -d build/web`).

## API Endpoints

### Authentication
- `POST /api/auth/login` - Login user
- `POST /api/users/register` - Register new user

### Tasks
- `GET /api/tasks` - Get all user tasks
- `POST /api/tasks` - Create new task (title, description, category, priority)
- `PUT /api/tasks/{id}` - Update task
- `PUT /api/tasks/{id}/complete` - Mark task as completed (+10 XP)
- `DELETE /api/tasks/{id}` - Delete task
- `GET /api/tasks/stats` - Get task statistics

### Daily Challenges
- `GET /api/challenges/today` - Get today's challenge
- `PUT /api/challenges/{id}/complete` - Complete challenge (+20 XP, updates streak)

### Habits
- `GET /api/habits` - Get user's habits (with weekly check-in data)
- `POST /api/habits` - Create habit (name, icon)
- `PUT /api/habits/{id}` - Update habit
- `DELETE /api/habits/{id}` - Delete habit
- `PUT /api/habits/{id}/checkin` - Toggle today's check-in (+5 XP)

### Analytics
- `GET /api/analytics/weekly` - Last 7 days of task completions & habit check-ins

### Streaks
- `GET /api/streak` - Get user's current and longest streak

### Profile & XP
- `GET /api/users/profile` - Profile with stats, XP, level, gems, avatar, and badges
- `PUT /api/users/xp` - Award XP (body: `{"amount": 15}`)
- `PUT /api/users/xp-goal` - Set daily XP goal (body: `{"goal": 20}`)
- `PUT /api/users/avatar` - Set avatar emoji (body: `{"avatar": "😀"}`)
- `POST /api/users/streak-freeze` - Buy a streak freeze with gems

### Daily Quests
- `GET /api/quests/today` - Get today's quests (with gems rewards)
- `POST /api/quests/{id}/claim` - Claim a quest reward

### Leaderboard
- `GET /api/leaderboard` - Weekly XP leaderboard with your rank, league, gems & avatar

## Gamification Rules

| Action                | XP   |
|-----------------------|------|
| Complete a task       | +10  |
| Complete a challenge  | +20  |
| Habit check-in        | +5   |
| Focus session (Pomodoro) | +15 |

- **Level** = `XP / 100 + 1` (Level 1 → 100 XP to Level 2, and so on)
- **Badges**: First Task, Task Rookie (10), Task Master (50), 3/7/30-day streaks,
  Level 5, Level 10, Habit Builder, Consistent (10 check-ins)
- **Gems 💎** — earned alongside XP (tasks, challenges, habits, focus sessions) and quest claims
- **Quests** — 4 daily quests; claim each for gems (e.g. "Complete 3 tasks")
- **Streak Freeze** — costs 20 gems, keeps your streak alive for one missed day
- **XP Goal** — set between 5 and 200; progress ring shown on the dashboard
- **Leagues** — weekly XP rank determines your tier: Bronze, Silver, Gold, Platinum, Diamond

## User Flow

1. **Launch App** → Login screen (or Dashboard if already logged in)
2. **Register** → Create new account (email, password, name)
3. **Login** → Authenticate with credentials
4. **Dashboard** → View tasks, daily challenge, and streaks
5. **Manage Tasks** → Create, edit, complete, or delete tasks
6. **View Profile** → Check statistics and logout

## Authentication Flow

1. User enters credentials on login screen
2. Frontend sends credentials to `/api/auth/login`
3. Backend validates credentials and returns JWT token (~1h expiry)
4. Frontend stores token in **FlutterSecureStorage** (Android Keystore / iOS Keychain)
5. Token is included in `Authorization: Bearer <token>` header for subsequent requests
6. Backend's JwtFilter validates token for protected endpoints
7. On 401: token is cleared, `sessionExpired` fires, user is redirected to Login
8. Startup: `validateToken()` probes the server; expired tokens go to Login instead of a broken Home
9. Debug builds: gear icon on login screen lets you change server URL at runtime

## Key Fixes & Improvements

✅ JWT Filter properly configured and registered in SecurityConfig
✅ Task ownership validation - users can only modify their own tasks
✅ User-specific task filtering
✅ Token-based session persistence
✅ Registration screen with validation
✅ Auto-login based on stored token
✅ Error handling and user feedback
✅ Login screen layout crash fixed (gold + purple gradient theme rendering on web)
✅ FAB hero-tag collision fixed — unique `heroTag` per FloatingActionButton (web crash on app start)
✅ Gems, quests, leaderboard, streak freeze, XP goal, avatars, and rewards store
✅ Honest task completion — optional one-line note on completing a task, saved & shown in Recent Wins
✅ Anti-cheat nudge — tasks can't be checked off within 30s of creation (gentle honesty guard)
✅ **UI v2** — Material 3 design system, glass cards, gradient heroes, animated counters, responsive nav, dark-mode parity
✅ **Security hardening (v4)** — JWT secret in env vars, BCrypt 12, ownership checks, input validation, GlobalExceptionHandler, user enumeration prevention, CORS restricted, Docker secrets, .gitignore for .env
✅ **Secure token storage (v4)** — FlutterSecureStorage (Android Keystore / iOS Keychain) instead of SharedPreferences
✅ **Runtime server config (v4)** — debug builds: gear icon to change server URL without rebuild
✅ **Snackbar overlap fix (v4)** — global ScaffoldMessenger key prevents stacking snackbars
✅ **UI compaction (v4.1)** — compact login/register/dashboard, ~350px saved on login screen
✅ **Registration success dialog (v4.1)** — "Account Created!" dialog with Blaze mascot replaces snackbar
✅ **Blaze mascot (v4.1)** — animated flame spirit with 7 moods on splash, login, dashboard, and registration
✅ **`initBaseUrl()` priority fix (v4.1)** — compile-time API_URL always overrides stored SharedPreferences
✅ **Session expiry handling (v3)** — 401 responses auto-redirect to login; splash screen validates token at startup

## Testing the App

### Test Credentials (after registration)
```
Email: test@example.com
Password: password123
```

### Basic Test Flow
1. Launch app → Register new account
2. Login with credentials
3. Create a few tasks
4. Mark tasks as completed
5. View statistics in profile
6. Logout and re-login to verify token persistence

## Database Schema

### Users Table
```sql
CREATE TABLE users (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(255),
  email VARCHAR(255) UNIQUE,
  password VARCHAR(255),
  xp INT DEFAULT 0
);
```

### Tasks Table
```sql
CREATE TABLE tasks (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT REFERENCES users(id),
  title VARCHAR(255),
  description TEXT,
  completed BOOLEAN DEFAULT FALSE,
  category VARCHAR(50),
  priority VARCHAR(50),
  completed_at DATE
);
```

### Habits Table
```sql
CREATE TABLE habits (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT REFERENCES users(id),
  name VARCHAR(255),
  icon VARCHAR(10)
);

CREATE TABLE habit_check_ins (
  habit_id BIGINT REFERENCES habits(id),
  check_ins DATE
);
```

### Streaks Table
```sql
CREATE TABLE streaks (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT REFERENCES users(id),
  current_streak INT DEFAULT 0,
  longest_streak INT DEFAULT 0
);
```

### Daily Challenges Table
```sql
CREATE TABLE daily_challenges (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(255),
  description TEXT
);
```

### User Daily Challenges Table
```sql
CREATE TABLE user_daily_challenges (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT REFERENCES users(id),
  challenge_id BIGINT REFERENCES daily_challenges(id),
  completed BOOLEAN DEFAULT FALSE,
  date DATE
);
```

## Troubleshooting

### Backend Issues

**Database Connection Failed**
- Ensure PostgreSQL is running (or Docker container is up)
- Check database credentials in `.env` or `application.properties`
- Verify database exists: `psql -U postgres -l`
- If using Docker, try `docker compose down -v && docker compose up -d --build` (fresh DB)

**Port Already in Use**
- Change port in `application.properties`: `server.port=8081`

**JWT Token Invalid**
- Ensure token is properly formatted: `Bearer <token>`
- Check token expiration (default: 1 hour)
- If you see "Invalid credentials" on valid login, check that `JWT_SECRET` is set in your env

### Frontend Issues

**Cannot Connect to Backend**
- Verify backend is running on correct port
- For Android emulator: use `10.0.2.2:8080` instead of `localhost:8080`
- For physical device: use your machine's LAN IP
- In debug builds: tap the gear icon on the login screen to change server URL
- Check firewall settings (allow TCP 8080)

**Session Expires Immediately**
- Your JWT secret may have changed (different `.env` values between runs)
- With `ddl-auto=create`, all data is wiped on restart — users must re-register

**SharedPreferences / SecureStorage Errors**
- Clear app cache: `flutter clean`
- Uninstall app and reinstall (tokens in Keystore/Keychain may persist across uninstalls)

**Build Errors**
- Run `flutter pub get` again
- Update Flutter: `flutter upgrade`

## Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature/your-feature`
3. Commit changes: `git commit -m "Add feature"`
4. Push to branch: `git push origin feature/your-feature`
5. Open pull request

## Future Enhancements

- [x] Dark mode support
- [x] Advanced analytics and progress charts
- [x] Custom habit tracking
- [x] Gems, quests, streak freeze & XP goal
- [x] Leaderboard, leagues, avatars & rewards store
- [x] Offline-first sync *(in progress)*
- [ ] Push notifications for daily challenges
- [ ] Social features (share streaks, challenges)
- [ ] Multiple languages support
- [ ] Team/group challenges
- [ ] Calendar view of task history

## License

This project is open source and available under the MIT License.

## Support

For issues or questions, please create an issue on GitHub.

## Authors

- Karthick (Backend & Frontend)

---

**Happy Routine Building! 🎯**
