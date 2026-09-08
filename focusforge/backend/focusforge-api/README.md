# FocusForge API

## Local Run

The API defaults to the `local` profile with an in-memory H2 database.

```powershell
cd focusforge/backend/focusforge-api
./mvnw spring-boot:run
```

If Maven wrapper is not generated, use the local Maven installation:

```powershell
mvn spring-boot:run
```

Demo users are seeded automatically:

| Email | Password | Role |
| --- | --- | --- |
| `demo@focusforge.app` | `FocusForge123!` | USER |
| `admin@focusforge.app` | `FocusForge123!` | USER, ADMIN |

## Production Run

Use `SPRING_PROFILES_ACTIVE=prod` and provide PostgreSQL, Redis, JWT, Stripe, FCM, and AWS variables from secrets.

