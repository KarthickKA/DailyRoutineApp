# FocusForge Deployment, Testing, and Roadmap

## 1. Deployment Architecture

```mermaid
flowchart TB
  Users["Mobile/Web Users"] --> CloudFront["CloudFront CDN"]
  Users --> ALB["AWS ALB"]
  CloudFront --> S3Static["S3 Static Assets"]
  ALB --> EKS["EKS Cluster"]
  EKS --> ApiPods["Spring Boot API Pods"]
  EKS --> WorkerPods["Worker Pods"]
  ApiPods --> RDS["RDS PostgreSQL Multi-AZ"]
  ApiPods --> Redis["ElastiCache Redis"]
  ApiPods --> S3["S3 Private Buckets"]
  WorkerPods --> FCM["Firebase Cloud Messaging"]
  WorkerPods --> Stripe["Stripe"]
  WorkerPods --> Analytics["PostHog/Mixpanel"]
  ApiPods --> Secrets["AWS Secrets Manager"]
  EKS --> Observability["Prometheus/Grafana/CloudWatch"]
```

## 2. Cloud Infrastructure

AWS components:
- VPC across 3 availability zones
- Public subnets for ALB, NAT gateway
- Private subnets for EKS nodes, RDS, Redis
- EKS for API and worker workloads
- RDS PostgreSQL Multi-AZ
- ElastiCache Redis
- S3 private buckets for exports, avatars, backups, AI artifacts
- CloudFront for static content and downloads
- Route 53 for DNS
- ACM for TLS certificates
- Secrets Manager for credentials
- KMS for encryption keys
- CloudWatch, OpenTelemetry collector, Prometheus, Grafana
- WAF for edge protection

## 3. Kubernetes Design

Namespaces:
- `focusforge-staging`
- `focusforge-production`
- `observability`
- `ingress`

Workloads:
- `focusforge-api`
- `focusforge-worker`
- `focusforge-ai-orchestrator`
- `focusforge-admin`

Production settings:
- Minimum 3 API replicas
- PodDisruptionBudgets
- HorizontalPodAutoscaler
- readiness/liveness/startup probes
- resource requests and limits
- rolling deployments
- sealed secrets or external-secrets operator

## 4. CI/CD

Pipeline stages:
1. Static analysis
2. Unit tests
3. Contract tests
4. Build Docker image
5. Dependency and container scanning
6. Push image
7. Deploy to staging
8. Run smoke and e2e tests
9. Manual approval for production
10. Progressive production rollout

Recommended tools:
- GitHub Actions
- Flyway
- Docker Buildx
- Trivy or Grype
- Helm or Kustomize
- Terraform

## 5. Testing Strategy

### Backend

| Test type | Scope |
| --- | --- |
| Unit | Services, validators, mappers, AI prompt builders |
| Repository | JPA queries with Testcontainers PostgreSQL |
| Integration | Controller + security + DB |
| Contract | OpenAPI request/response compatibility |
| Security | Auth, authorization, rate limits, IDOR checks |
| Load | k6 tests for dashboard, check-ins, focus completion |

### Flutter

| Test type | Scope |
| --- | --- |
| Unit | Domain logic, repositories, timers |
| Widget | Screens, states, empty/error/loading |
| Golden | Key dashboards and cards |
| Integration | Onboarding, focus session, habit check-in, journal |
| Offline | Outbox sync and conflict behavior |

### AI

| Test type | Scope |
| --- | --- |
| Prompt eval | Daily task quality, safety, JSON validity |
| Regression | Prompt version behavior |
| Cost tests | Token budget per feature |
| Safety | Crisis, medical, shame language, privacy leakage |

### Non-Functional

- p95 API latency
- database index coverage
- Redis failover behavior
- RDS restore drills
- notification delivery latency
- crash-free sessions
- accessibility checks

## 6. Implementation Roadmap

### Phase 0: Foundation, Weeks 1-2

Deliverables:
- Product analytics plan
- Design system
- Flutter app shell
- Spring Boot project shell
- Auth, user profile, onboarding
- PostgreSQL schema and Flyway
- CI pipeline

Exit criteria:
- User can register, log in, complete onboarding.
- Staging deployment works.

### Phase 1: MVP, Weeks 3-12

Deliverables:
- Today dashboard
- Habits
- Goals
- Tasks
- Pomodoro focus sessions
- Journal
- Mood tracking
- Learning tracker basics
- AI daily task generation
- Push reminders
- Basic analytics dashboard
- Free and Pro entitlements

Exit criteria:
- Beta users can use FocusForge daily.
- D7 retention, AI task acceptance, and focus completion are tracked.

### Phase 2: Paid Beta, Months 4-5

Deliverables:
- Stripe subscription
- Weekly AI review
- Advanced analytics
- Exports
- Challenge MVP
- Rewards and badges
- Admin panel MVP

Exit criteria:
- Payment conversion measurable.
- Support and moderation workflows operate.

### Phase 3: Public Launch, Months 6-8

Deliverables:
- Creator-led challenges
- Referral program
- Better AI coach memory
- Notification optimization
- App store optimization
- Production observability hardening

Exit criteria:
- Public launch ready with SLOs, incident response, support playbook.

### Phase 4: Scale to 100,000+ Users, Months 9-15

Deliverables:
- Read replicas
- Queue-based notification and AI jobs
- Partitioned event tables
- Admin analytics
- Enterprise team plans
- SSO/SAML
- Advanced privacy/export tooling

Exit criteria:
- Core endpoints sustain target load with p95 under 250 ms.
- AI and notification workloads are decoupled from core API.

## 7. Production SLOs

| Service | SLO |
| --- | --- |
| API availability | 99.9% |
| Core read p95 | < 250 ms |
| Core write p95 | < 400 ms |
| AI daily task p95 | < 8 seconds async or < 3 seconds cached |
| Notification scheduling | 99% sent within 5 minutes |
| Crash-free sessions | > 99.5% |

