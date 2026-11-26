# Prompt: Integrate Client Session Persistence & Restore (Subsyra Web)

Use this document as a complete implementation brief for an agent or developer working in the `Subsyra/` Flutter app.

---

## Context

| Item | Detail |
|------|--------|
| **Project** | `Subsyra/` — Flutter web portal (GetX, Dio, GetStorage, Clean Architecture) |
| **Problem** | After login, closing the browser tab and reopening the app always shows the Login screen, even though the JWT may still be in local storage |
| **Expected UX** | Valid stored session → brief splash → dashboard (or last safe route). No token or invalid token → login |

---

## Root cause (already identified in codebase)

1. Tokens **are** persisted via `AppMethod` / `GetStorage` (`auth_token`, user cache) in `lib/data/methods/app_method.dart`.
2. `AuthService._persistLoginSession` saves the token on login/2FA in `lib/data/services/auth_service.dart`.
3. `GlobalController._loadPersistedSettings` sets `isAuthenticated` from `AppMethod.hasToken()` and may call `GET /users/me` — but this does **not** drive first navigation.
4. `SplashController.navigateToDestination()` **always** calls `Get.offAllNamed(Routes.login)` in `lib/presentation/splash/controllers/splash.controller.dart`.
5. There is **no** dedicated SessionManager, **no** route auth middleware, **`refresh_token` is never set** on login, and `LoginResponseModel` has no refresh token field.

**Goal:** Implement a full **client session lifecycle**: persist → restore on cold start → protect routes → validate/rehydrate user → clear on logout/401, with correct behavior on **Flutter web** (localStorage via GetStorage).

---

## Out of scope

- Refresh-token rotation (unless backend adds a refresh API and response field).
- Replacing server-side session APIs (`/users/sessions`, revoke, etc.) — only align client behavior with existing Profile flows.

---

## Requirements

### 1. SessionManager (new module)

Add `lib/infrastructure/session/session_manager.dart` (or `lib/data/session/`) as the **single authority** for client session state.

| Method / property | Behavior |
|-------------------|----------|
| Storage | Delegate read/write to `AppMethod` only — no direct `GetStorage` in feature modules |
| `hasStoredSession` | `AppMethod.hasToken()` |
| `restoreSession()` | No token → unauthenticated. With token → `GET /users/me` via `AuthService.getCurrentUser()`. Success → `GlobalController.syncCurrentUser`. 401/invalid → clear session, unauthenticated |
| `establishSession(LoginResponseModel)` | After login/2FA — persist token + user (coordinate with `AuthService._persistLoginSession`; avoid duplicate or conflicting writes) |
| `terminateSession({bool callApi})` | Optional `DELETE /users/logout`, then `AppMethod.clearSession()` + reset `GlobalController` (align with `logout` / `_clearSessionState`) |

Introduce a small result type, e.g. `SessionRestoreResult` with `authenticated`, optional `user`, optional `failureReason`.

Optional: persist `session_id` from login when backend returns it.

### 2. Splash → correct destination

Update `SplashController` and `test/splash_screen_test.dart`:

After branding delay:

1. Await `SessionManager.restoreSession()` (or equivalent via `GlobalController`).
2. Navigate:
   - **Authenticated** → `Get.offAllNamed(Routes.dashboard)` (or document role-based default).
   - **Not authenticated** → `Get.offAllNamed(Routes.login)`.
3. Do not navigate at a fixed timer **before** restore completes. Combine minimum splash branding with awaited restore (and a reasonable max timeout → login on failure).

`GlobalController` is registered in `main.dart` before `runApp` — restore may use `GlobalController.to`.

### 3. Route protection (auth middleware)

Implement GetX middleware, e.g. `AuthMiddleware` and optionally `GuestMiddleware`.

| Route type | Paths |
|------------|--------|
| **Public** | `/splash`, `/login` |
| **Protected** | `/dashboard`, `/landing`, `/subscriptions`, `/plans`, `/customers`, `/invoices`, `/payments`, `/analytics`, `/settings`, `/profile` |

Rules:

- Protected route + no valid session → redirect to `Routes.login`.
- `/login` + authenticated → redirect to `Routes.dashboard`.

Register middleware on `GetPage` entries in `lib/infrastructure/navigation/navigation.dart`.

**Web:** Deep link to a protected path with valid token → allow. Without token → login.

### 4. Unify session clearing

Single code path for:

- `GlobalController.handleSessionExpired`
- `ApiClient.handleUnauthorizedSession`
- `AuthService.logout`
- Manual logout in UI

All should use `SessionManager.terminateSession` or a shared helper. Preserve existing user-facing 401 snackbars when not on login.

### 5. Login flow

In `LoginController._completeLogin`:

- Centralize session establishment through SessionManager or coordinated `AuthService` calls.
- Ensure token is persisted **before** navigation to dashboard.

Note: `rememberMe` today only affects saved emails — **do not** gate token persistence on `rememberMe` unless product explicitly requires it.

### 6. Web persistence

- `GetStorage.init()` in `main()` must run before any session read (already present).
- Document that sessions survive tab close via browser localStorage.

### 7. Testing

| Layer | Cases |
|-------|--------|
| **Unit** | SessionManager: no token; mock 200 `/users/me`; mock 401 clears session |
| **Widget** | Splash navigates to dashboard vs login based on restore outcome |
| **Widget** | Authenticated user cannot stay on login (middleware or controller) |
| **Regression** | Update splash tests; keep login/dashboard tests green |

Use `AppMethod` in-memory test storage where applicable.

### 8. Code quality

- Follow existing GetX bindings and architecture rules.
- Minimal diff — no unrelated refactors.
- Run `flutter analyze` and affected tests before completion.

---

## Acceptance criteria (manual QA on web)

- [ ] Login → dashboard → **close tab** → reopen → **dashboard** (splash OK), profile loads.
- [ ] Logout → reopen → **login**.
- [ ] Invalid/expired token at splash (`/users/me` 401) → **login**, storage cleared, no stuck splash.
- [ ] Deep link to protected route without token → **login**.
- [ ] Visit `/login` while logged in → **dashboard**.
- [ ] 2FA login persists session and survives reload like normal login.

---

## Files likely touched

| Action | Path |
|--------|------|
| **New** | `lib/infrastructure/session/session_manager.dart` |
| **New** | `lib/infrastructure/session/session_restore_result.dart` |
| **New** | `lib/infrastructure/navigation/middleware/auth_middleware.dart` |
| **Edit** | `lib/presentation/splash/controllers/splash.controller.dart` |
| **Edit** | `lib/infrastructure/navigation/navigation.dart` |
| **Edit** | `lib/controllers/global.controller.dart` |
| **Edit** | `lib/data/methods/api_client.dart` |
| **Edit** | `lib/data/services/auth_service.dart` (if deduping persist) |
| **Edit** | `lib/presentation/login/controllers/login.controller.dart` |
| **Tests** | `test/splash_screen_test.dart`, new `test/session_manager_test.dart` |

---

## Deliverables

1. Implementation meeting all acceptance criteria.
2. Short operational doc (e.g. `docs/session-restore.md`): splash → restore → route flow; public vs protected routes; 401 behavior.
3. Brief QA notes listing behavior changes.

---

## Instruction to executor

> Implement the above in `Subsyra/` end to end. Do not add refresh-token flows without a backend contract. Session continuity relies on stored JWT plus validation via `GET /users/me` and existing 401 handling. Prefer a dedicated `SessionManager` over scattering logic in splash and controllers.