# FocusForge

FocusForge is an AI-powered productivity SaaS ecosystem for students, developers, working professionals, content creators, and entrepreneurs. It combines habit tracking, goal planning, Pomodoro focus sessions, journaling, mood tracking, learning progress, analytics, coaching, community challenges, rewards, and AI-generated daily tasks.

This package is a production blueprint for building FocusForge with Flutter, Spring Boot, PostgreSQL, Redis, AWS S3, Firebase Cloud Messaging, PostHog or Mixpanel, local ML models, LLM integrations, Docker, Kubernetes, and AWS.

## Artifact Map

| File | Purpose |
| --- | --- |
| [docs/01-product-strategy-prd.md](docs/01-product-strategy-prd.md) | PRD, positioning, goals, personas, journey, features, subscription model, launch strategy |
| [docs/02-ux-flutter-design.md](docs/02-ux-flutter-design.md) | Flutter IA, screen designs, navigation, state management, offline strategy |
| [docs/03-backend-architecture.md](docs/03-backend-architecture.md) | Spring Boot architecture, services, modules, scaling, notification, analytics, admin |
| [docs/04-security-auth.md](docs/04-security-auth.md) | JWT auth flow, RBAC, data security, privacy, abuse controls |
| [docs/05-deployment-testing-roadmap.md](docs/05-deployment-testing-roadmap.md) | AWS/Kubernetes deployment, testing strategy, roadmap from MVP to enterprise |
| [database/schema.sql](database/schema.sql) | PostgreSQL schema for users, goals, habits, focus, journal, mood, learning, AI, community, gamification, subscriptions, admin |
| [api/openapi.yaml](api/openapi.yaml) | REST API contracts for mobile app, AI features, admin, analytics, notifications |
| [architecture/folder-structure.md](architecture/folder-structure.md) | Recommended monorepo layout for Flutter, Spring Boot, infra, tests, and docs |

## Product Principles

1. Make the next useful action obvious.
2. Convert intention into daily execution.
3. Coach with context, not generic advice.
4. Reward consistency without exploiting anxiety.
5. Keep private reflection private by default.
6. Design for 100,000+ users from the start, but ship the MVP with disciplined scope.

## System Summary

```mermaid
flowchart LR
  Flutter["Flutter Mobile/Web"] --> ApiGateway["AWS ALB / API Gateway"]
  ApiGateway --> Backend["Spring Boot API"]
  Backend --> Postgres["PostgreSQL / RDS"]
  Backend --> Redis["Redis / ElastiCache"]
  Backend --> S3["AWS S3"]
  Backend --> FCM["Firebase Cloud Messaging"]
  Backend --> Analytics["PostHog or Mixpanel"]
  Backend --> AI["AI Orchestrator"]
  AI --> LocalML["Local ML Models"]
  AI --> LLM["LLM Provider"]
  Backend --> Admin["Admin Panel"]
```

## Recommended MVP Scope

Ship in 12 weeks with authentication, onboarding, habits, goals, focus sessions, journal, mood, AI daily task generation, basic analytics, push reminders, subscriptions, and lightweight gamification. Community challenges, advanced coaching, team plans, and enterprise controls follow after product-market signal.

