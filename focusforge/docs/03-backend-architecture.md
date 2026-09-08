# FocusForge Spring Boot Backend Architecture

## 1. Architecture Style

Start as a modular monolith with strict package boundaries. This is faster to build, easier to test, and suitable for 100,000+ users when deployed horizontally with proper caching, indexing, async jobs, and database discipline.

Extract microservices later only for:
- AI orchestration
- Notification delivery
- Analytics/event ingestion
- Billing/webhook processing

## 2. Core Runtime

| Area | Technology |
| --- | --- |
| API | Spring Boot |
| Security | Spring Security, JWT, refresh tokens |
| Persistence | Spring Data JPA, PostgreSQL |
| Cache | Redis |
| Async jobs | Spring Scheduler initially, then SQS/EventBridge or Kafka |
| Storage | AWS S3 |
| Notifications | Firebase Cloud Messaging |
| Analytics | PostHog or Mixpanel |
| Billing | Stripe |
| Observability | OpenTelemetry, Prometheus, Grafana, CloudWatch, Sentry |

## 3. Backend Modules

| Module | Responsibilities |
| --- | --- |
| `auth` | Registration, login, refresh, logout, email verification, password reset |
| `user` | Profiles, preferences, onboarding, devices |
| `habit` | Habit definitions, schedules, check-ins, streaks |
| `goal` | Goals, milestones, linked objects, reviews |
| `task` | Manual and AI-generated daily tasks |
| `focus` | Pomodoro templates, sessions, distractions, focus stats |
| `journal` | Entries, prompts, tags, AI summary permissions |
| `mood` | Mood logs, energy/stress/sleep signals |
| `learning` | Skills, resources, learning sessions |
| `analytics` | Aggregates, dashboards, weekly reports |
| `ai` | Prompt orchestration, model routing, coach memory, safety |
| `community` | Challenges, participants, check-ins, leaderboard |
| `gamification` | XP, levels, badges, quests, rewards |
| `notification` | Preferences, schedules, delivery, FCM tokens |
| `billing` | Plans, subscriptions, Stripe webhooks, entitlements |
| `admin` | Admin users, RBAC, moderation, audit logs |
| `common` | Exceptions, validation, idempotency, pagination, auditing |

## 4. Request Flow

```mermaid
sequenceDiagram
  participant App as Flutter App
  participant API as Spring Boot API
  participant Redis as Redis
  participant DB as PostgreSQL
  participant AI as AI Orchestrator
  App->>API: GET /v1/today
  API->>Redis: read cached dashboard
  alt cache hit
    Redis-->>API: dashboard JSON
  else cache miss
    API->>DB: load habits/tasks/goals/focus/mood
    API->>Redis: cache dashboard short TTL
  end
  API-->>App: TodayDashboardResponse
  App->>API: POST /v1/ai/daily-tasks/generate
  API->>AI: build context + route model
  AI-->>API: ranked task suggestions
  API->>DB: persist AI tasks and audit
  API-->>App: task suggestions
```

## 5. Scaling for 100,000+ Users

### API

- Stateless Spring Boot pods behind AWS ALB.
- Horizontal Pod Autoscaler based on CPU, memory, p95 latency, and request rate.
- Use connection pooling with HikariCP.
- Keep p95 core endpoints under 250 ms through indexes and cache.
- Use CDN for static assets and S3 downloads.

### Database

- AWS RDS PostgreSQL Multi-AZ.
- Read replicas for analytics-heavy reads.
- Partition high-volume event tables by month.
- Keep OLTP writes normalized; move long-term analytics to warehouse later.
- Apply Flyway migrations.

### Redis

Use Redis for:
- Refresh token session metadata
- Rate limit counters
- Today dashboard cache
- Leaderboards
- Idempotency keys
- Job locks

### Async Processing

Initial:
- Spring scheduled jobs for reminders, report generation, streak reconciliation.

Scale:
- AWS SQS queues for notifications and AI jobs.
- EventBridge for scheduled triggers.
- Kafka/MSK only when event streaming complexity is justified.

## 6. AI Architecture

### AI Orchestrator Responsibilities

1. Build user context from goals, habits, tasks, focus sessions, mood, learning, preferences.
2. Apply privacy and subscription policies.
3. Select model path: local ML or LLM.
4. Run safety filters.
5. Return structured JSON suggestions.
6. Persist prompt version, model, latency, cost, and user feedback.

### Local ML Use Cases

- Habit success prediction
- Churn risk scoring
- Mood/focus correlation classification
- Reminder timing optimization
- Content moderation pre-filter

### LLM Use Cases

- Daily task generation
- Weekly reflection summary
- Goal decomposition
- Journal insight summary with explicit user consent
- Coach conversation
- Recovery plan after missed streak

### AI Guardrails

- No medical diagnosis or therapy claims.
- Avoid shame-based productivity language.
- Use crisis-safe response patterns for self-harm indicators and route to support resources.
- Do not process private journal entries unless user opts in.
- Store prompt and response metadata for audit, not raw private content unless required and consented.

## 7. Notification System

Notification types:
- Habit reminder
- Focus session start
- Break reminder
- Daily plan
- Weekly report
- Challenge check-in
- Streak risk
- Subscription/billing
- Security alerts

Design:
- `notification_preferences` defines user-level rules.
- `notification_schedules` stores scheduled jobs.
- `device_tokens` stores FCM tokens.
- Backend emits notification jobs to queue.
- Worker personalizes and sends via FCM.
- Delivery receipts update notification state.

## 8. Analytics Dashboard

Backend generates:
- Daily aggregates per user
- Weekly aggregates per user
- Challenge aggregates
- Cohort metrics for admin
- Subscription funnel metrics

User analytics:
- Focus minutes by goal/category
- Habit completion
- Mood-energy-focus correlation
- Learning hours
- Goal progress
- Best time-of-day for focus
- AI task acceptance and completion

Admin analytics:
- DAU/WAU/MAU
- Activation funnel
- Retention cohorts
- AI usage and cost
- Notification opt-outs
- Revenue and churn
- Abuse/moderation queue

## 9. Admin Panel

Roles:
- Super admin
- Support agent
- Content manager
- Community moderator
- Billing operator
- Data analyst

Capabilities:
- Search users
- View profile, subscription, device, support history
- Manage public templates and challenges
- Review reported content
- Send targeted notification campaigns
- Inspect AI prompt versions and failures
- Export audit logs
- Disable accounts

Every sensitive admin action must create an audit log row.

