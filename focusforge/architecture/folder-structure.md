# FocusForge Folder Structure

This structure keeps product documentation, app code, backend code, infrastructure, database migrations, and tests independently maintainable while still living in one monorepo.

```text
focusforge/
  README.md
  docs/
    01-product-strategy-prd.md
    02-ux-flutter-design.md
    03-backend-architecture.md
    04-security-auth.md
    05-deployment-testing-roadmap.md
  architecture/
    folder-structure.md
    diagrams/
      context.mmd
      deployment.mmd
      data-flow.mmd
  api/
    openapi.yaml
    postman/
      focusforge.postman_collection.json
  database/
    schema.sql
    migrations/
      V001__core_identity.sql
      V002__productivity_modules.sql
      V003__ai_gamification_community.sql
      V004__billing_admin_audit.sql
  backend/
    focusforge-api/
      pom.xml
      Dockerfile
      src/
        main/
          java/com/focusforge/api/
            FocusForgeApplication.java
            auth/
            user/
            habit/
            goal/
            task/
            focus/
            journal/
            mood/
            learning/
            analytics/
            ai/
            community/
            gamification/
            notification/
            billing/
            admin/
            common/
          resources/
            application.yml
            application-local.yml
            application-prod.yml
        test/
          java/com/focusforge/api/
      src/integration-test/
  frontend/
    focusforge_app/
      pubspec.yaml
      analysis_options.yaml
      lib/
        main.dart
        app/
          app.dart
          router.dart
          theme/
          localization/
        core/
          config/
          constants/
          errors/
          network/
          storage/
          analytics/
          notifications/
          widgets/
        features/
          auth/
          onboarding/
          dashboard/
          habits/
          goals/
          tasks/
          focus/
          journal/
          mood/
          learning/
          ai_coach/
          challenges/
          rewards/
          analytics/
          subscription/
          settings/
        shared/
          domain/
          presentation/
      test/
      integration_test/
  admin/
    focusforge-admin/
      package.json
      src/
        app/
        modules/
          users/
          content/
          challenges/
          moderation/
          billing/
          analytics/
          support/
  ai/
    orchestrator/
      prompts/
      safety/
      evaluation/
      model_registry/
      notebooks/
  devops/
    docker/
      docker-compose.local.yml
    kubernetes/
      base/
      overlays/
        staging/
        production/
    terraform/
      modules/
        vpc/
        eks/
        rds/
        redis/
        s3/
        observability/
      envs/
        staging/
        production/
  tests/
    load/
      k6/
    contract/
    e2e/
  scripts/
    bootstrap.ps1
    migrate.ps1
    seed-local.ps1
```

## Module Ownership

| Area | Primary owner | Notes |
| --- | --- | --- |
| `frontend/focusforge_app` | Flutter team | Feature-first folders, Riverpod or Bloc, typed API clients |
| `backend/focusforge-api` | Backend team | Modular monolith first, extract services only after scale pressure |
| `database` | Backend + data | Flyway migrations, schema review required |
| `ai` | AI/product engineering | Prompt registry, safety policies, eval datasets |
| `devops` | Platform | Terraform, Kubernetes manifests, CI/CD |
| `admin` | Internal tools | React or Flutter web admin, strict RBAC |

