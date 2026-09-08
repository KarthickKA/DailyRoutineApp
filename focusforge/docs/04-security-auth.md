# FocusForge Security, JWT, and Privacy Design

## 1. Authentication Flow

### Registration

1. User submits email, password, display name, timezone.
2. Backend validates password policy and email uniqueness.
3. Password is hashed with BCrypt or Argon2.
4. User is created as `PENDING_EMAIL_VERIFICATION`.
5. Email verification token is created and sent.
6. Access token and refresh token may be issued with limited privileges, or login may be blocked until verification depending on risk policy.

### Login

1. User submits credentials.
2. Backend authenticates with Spring Security.
3. Backend checks account status, MFA requirement, and rate limits.
4. Backend issues:
   - Access JWT: 15 minutes
   - Refresh token: 30 days, rotating
5. Refresh token hash is stored in PostgreSQL and session metadata cached in Redis.
6. Flutter stores tokens in secure storage.

### Refresh

1. App sends refresh token.
2. Backend validates token hash, expiry, rotation family, and device.
3. Backend invalidates old refresh token.
4. Backend issues new access token and refresh token.
5. Suspicious reuse revokes the token family.

### Logout

1. App calls logout for current device or all devices.
2. Backend revokes refresh tokens.
3. Access token expires naturally.
4. High-risk endpoints can check token denylist until expiry.

## 2. JWT Claims

```json
{
  "iss": "focusforge-api",
  "sub": "user_uuid",
  "aud": "focusforge-mobile",
  "iat": 1767225600,
  "exp": 1767226500,
  "jti": "token_uuid",
  "roles": ["USER"],
  "plan": "PRO",
  "email_verified": true,
  "session_id": "session_uuid"
}
```

## 3. Authorization

Use role-based access control plus ownership checks.

Roles:
- `USER`
- `CREATOR`
- `TEAM_ADMIN`
- `SUPPORT`
- `MODERATOR`
- `CONTENT_MANAGER`
- `BILLING_ADMIN`
- `SUPER_ADMIN`

Rules:
- Users can access only their own productivity data.
- Community challenge public data is visible based on challenge privacy.
- Admin access requires specific role and audit logging.
- Support impersonation requires reason, time limit, and audit event.

## 4. Security Controls

| Area | Control |
| --- | --- |
| Passwords | BCrypt/Argon2, minimum length, breach-list check |
| Transport | TLS 1.2+, HSTS |
| API abuse | IP, user, device, and endpoint rate limits |
| Input | Bean Validation, request DTO allowlists, size limits |
| SQL | JPA parameters, no string-built SQL |
| XSS | Admin panel output encoding, CSP |
| CSRF | Stateless mobile API, CSRF for browser admin if cookie-based |
| Secrets | AWS Secrets Manager |
| Storage | S3 private buckets, pre-signed URLs |
| Logs | No raw tokens, passwords, private journal content, or full AI prompts in logs |
| Audit | Admin actions, auth events, billing changes, data exports |

## 5. Privacy Design

Privacy defaults:
- Journal entries are private.
- AI processing for journal content is opt-in.
- Public challenge participation is explicit.
- Users can export data.
- Users can delete account and personal data subject to legal billing retention.

Data classification:
- Public: challenge titles, public templates
- Personal: profile, habits, goals, tasks, focus
- Sensitive: journal, mood, AI coach conversations
- Restricted: auth tokens, billing IDs, admin audit, security logs

## 6. AI Safety and Data Protection

Policies:
- Minimize prompt context to what is needed.
- Strip direct identifiers before external LLM calls where possible.
- Keep a prompt version registry.
- Store user feedback on AI quality.
- Allow users to clear coach memory.
- Use per-plan AI quotas and cost limits.

High-risk content handling:
- If self-harm or severe distress is detected, provide supportive language and encourage local emergency/support resources.
- Do not claim diagnosis.
- Escalate only where legally and operationally supported.

## 7. Compliance Readiness

Prepare for:
- GDPR-style access, export, deletion
- CCPA-style privacy rights
- SOC 2 controls for enterprise
- DPA for enterprise customers
- App Store privacy labels

Core evidence:
- Access logs
- Change management
- Incident response plan
- Vendor list
- Data retention policy
- Backup and restore tests

