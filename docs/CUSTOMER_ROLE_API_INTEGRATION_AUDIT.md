# Customer Role — API Integration Audit Report (`Subsyra/`)

**Scope:** `UserRole.customer` — sidebar routes, login, and shared shell actions customers actually see.

**Audit date:** November 27, 2026  
**Last updated:** November 27, 2026 (post-remediation for Plans marketing content & Subscriptions refund RBAC)

### Remediated since initial audit

| Item | Status |
|------|--------|
| Plans FAQ accordion | **Done** — `GET /api/plans/faqs` |
| Plans feature comparison matrix | **Done** — `GET /api/plans/feature-comparisons` |
| Issue Refund on Subscriptions ⋮ menu | **Done** — hidden for **Customer**; admin flow uses live payment + refund APIs |

---

## Customer navigation map

| Route | UI title | In customer sidebar? |
|--------|-----------|----------------------|
| `/dashboard` | Dashboard | Yes |
| `/plans` | Plans & Pricing | Yes |
| `/subscriptions` | My Subscriptions | Yes |
| `/invoices` | Billing & Invoices | Yes |
| `/profile` | My Profile | Yes |
| `/payments` | Payment History | **No** |
| `/settings` | Settings | **No** |
| `/customers`, `/analytics` | Blocked | Guard screen |

---

## Page-by-page: features vs API

### 1. Login (pre-auth)

| Feature | API wired? | Notes |
|---------|------------|--------|
| Email + password login | **Yes** | `POST /users/login` via `AuthService.login` |
| 2FA after login | **Yes** | `POST /users/login/2fa` |
| Remember me | Local only | Saved emails in `AppMethod` |
| **Forgot password?** | **No** | `onPressed: () {}` — no `AuthService` method |
| **Request access** | **No** | `onPressed: () {}` — no signup/request API |
| Social / SSO buttons (if any) | Not wired | Same pattern as forgot password |

**Hindi gap:** Login pe **Forgot password** aur **Request access** abhi sirf UI hai — backend API connect nahi hai.

---

### 2. Landing shell (all customer pages)

| Feature | API wired? | Notes |
|---------|------------|--------|
| Sidebar navigation | N/A | Client-side |
| Logout | **Yes** | `DELETE /users/logout` + session clear |
| Profile avatar → Profile | N/A | Navigation |
| **Notifications (bell)** | **No** | `onPressed: () {}` |
| **Support (sidebar)** | **No** | Only `logger.i` in `LandingController.onSupportPressed` |
| **Topbar “Search…”** | **No** | Updates `searchQuery` only; no page/API binding |
| Export CSV on Invoices | **Yes** | When on Invoices route |

**Hindi gap:** **Notifications**, **Support**, aur **global search** ke liye koi API / real behavior nahi hai.

---

### 3. Dashboard

| Feature | API wired? | Notes |
|---------|------------|--------|
| Customer hero (plan, renewal, amount) | **Yes** | `GET /dashboard` → `customerHero` |
| View Invoices / Manage Plan | Navigation only | → Invoices / Subscriptions |
| Period filter + Overview KPIs + charts | **Yes** | Same `GET /dashboard` with query params |
| Retry on error | **Yes** | `fetchDashboardData()` |

**Caveats (not missing API, but risky):**

- API fail par **static admin-style mock KPIs** dikh sakte hain (`DashboardController.kpiMetrics`).
- Customer ko hero ke neeche bhi full **Overview** section dikhta hai — data backend role se aana chahiye; UI role-specific hide nahi karti.

---

### 4. Plans & Pricing

| Feature | API wired? | Notes |
|---------|------------|--------|
| Plan cards (prices, trials) | **Yes** | `GET /plans`; fail → `defaultTiers` |
| Month/year toggle | Client | Affects which `plan_id` is used |
| Subscribe (no active sub) | **Yes** | `POST /subscription` → checkout → `POST /payments/checkout` → Razorpay → `POST /payments/verify` |
| Upgrade / downgrade | **Yes** | `preview-change`, `change-plan`, Razorpay when needed |
| Enterprise “Contact sales” | **Yes** | `POST /inquiries` |
| FAQ accordion | **Yes** | `GET /plans/faqs` via `PlanPricingService.getPlanFaqs()`; fallback `defaultFaqs` |
| Feature comparison matrix | **Yes** | `GET /plans/feature-comparisons` via `getPlanFeatureComparisons()`; fallback defaults |

Backend auto-seeds FAQ/comparison rows on first request when tables are empty (`content_services.py`).

---

### 5. My Subscriptions (list + details)

| Feature | API wired? | Notes |
|---------|------------|--------|
| List / filters / search | **Yes** | `GET /subscription` (customer scope, not `all_users`) |
| Hero, dunning, downgrade banners | **Yes** | From list DTOs; pre-load uses mocks |
| Pay Now / Complete Payment | **Yes** | `POST /payments/checkout` + Razorpay verify |
| Pause / Resume / Cancel / Reactivate / Cancel downgrade | **Yes** | `POST /subscription/{id}/…` |
| View details | **Yes** | `GET /subscription/{id}/details` |
| Invoices in details | **Yes** | Part of details payload |
| Activity timeline | **Yes** | From details |
| Update payment method (details modal) | **Yes** | `POST /subscription/{id}/payment-method` (metadata, not Razorpay tokenization) |
| Update payment method (row menu) | **Partial** | Routes to **Pay Now** (Razorpay), not the metadata form |
| **Re-subscribe / Expired → “New Subscription”** | **Major gap** | Opens **`AddSubscriptionView`** — **mock flow**, local `buildNewSubscription()`; **no** `createSubscription` API |
| **Issue Refund** (⋮ menu) | **N/A for Customer** | Menu item **hidden** when `GlobalController.isCustomer`. Backend `POST /payments/{id}/refund` is **admin-only** (`403` for customers). Admins on the shared screen use `openIssueRefundFlow()` → `GET /payments`, `GET /payments/{id}/refunds`, then refund POST. |

**Hindi gap (critical):** **Expired** subscription par **Re-subscribe** wala **Add Subscription** wizard **pure mock** hai — customer ko **Plans** wale `POST /subscription` flow par le jana chahiye, yahan API integrate nahi hai.

---

### 6. Billing & Invoices

| Feature | API wired? | Notes |
|---------|------------|--------|
| List + KPI summary | **Yes** | `GET /invoices`, `GET /invoices/summary` |
| Filters / pagination | Client on API data | |
| View receipt / print | **Yes** | `getReceiptHtml` → clipboard |
| Download PDF | Same as receipt HTML | |
| Resend receipt | **Yes** | Invoice service |
| Export CSV | **Yes** | Customer topbar has Export |
| Mark paid / Void / Manual invoice | Hidden for customer | `_isAdmin` guards — correct |

Pre-API load: large **mock `invoicesList`** until first successful fetch.

---

### 7. My Profile

| Feature | API wired? | Notes |
|---------|------------|--------|
| General info save | **Yes** | `PATCH /users/me` |
| Avatar upload/delete | **Yes** | Profile picture endpoints |
| Password change | **Yes** | Auth service |
| 2FA setup/enable/disable/recovery codes | **Yes** | Auth service |
| Email verify resend/confirm | **Yes** | Auth service |
| Preferences & notifications | **Yes** | Included in profile payload + dedicated GET/PUT where used |
| Sessions list / revoke | **Yes** | `/users/me/sessions` |
| Export personal data | **Yes** | `GET /users/me/export` |
| Delete account | **Yes** | `DELETE /users/me` |

Works when `AppMethod.hasToken()` (`_hasLiveBackend`).

---

### 8. Not in customer menu but relevant

| Screen | Customer access | API status |
|--------|-----------------|------------|
| **Payments** (`PaymentScreen`) | Manual URL only; copy says “Payment History” in `LandingController` | **`PaymentController` uses only static mock seed list** — no `GET /payments` list load |
| **Settings** | No sidebar link | Full `SettingsController` mostly platform/admin config — intentionally out of scope for customer nav |

**Hindi gap:** Agar customer ko **Payment History** chahiye (subtitle mein hai), **Payments page par list API integrate hi nahi** — aur nav mein link bhi nahi.

---

## Summary: functionalities jahan API integration **baaki** / **incomplete** hai

### Critical (customer-visible broken or wrong path)

1. **Expired subscription → Re-subscribe** via `AddSubscriptionView` — local mock, no backend subscription create/checkout.
2. **Forgot password** — no reset API/UI handler.
3. **Request access / self-signup** — no API.

### Important (feature dikhती hai, kaam nahi / no backend)

4. **Notifications** (topbar bell).
5. **Support** (sidebar button).
6. **Global topbar search** — decorative only.
7. **Payments / Payment History** screen — **no fetch API** (mock data only); also **not in customer sidebar**.

### Partial / design note (API hai, behavior alag)

8. Row action **“Update Payment Method”** → Razorpay checkout, not `payment-method` POST (details modal does use API).

### Resilience (API fail)

9. Subscriptions, Invoices, Dashboard, Plans — **mock/fallback data** API fail ya first paint par dikha sakte hain (`hasLoadedFromApi` / empty API checks).

---

## Overall verdict

- **Core customer journey** (login, dashboard hero, plans subscribe/change + marketing FAQ/comparison, subscription lifecycle, Razorpay pay, invoices, profile) is **largely wired** to `DashboardService`, `PlanPricingService`, `SubscriptionService`, `InvoiceService`, `AuthService`, and Razorpay verify.
- **Remaining API gaps for CUSTOMER:** forgot password, request access, notifications, support, global search, **re-subscribe mock wizard**, and **entire Payments ledger page** (if product expects Payment History).
- **Admin-only actions on customer-shared screens** (e.g. Issue Refund) are now **hidden** for the customer role; customers do not see refund entry points on My Subscriptions.

---

## Key code references

| Area | Primary files |
|------|----------------|
| Customer nav | `lib/presentation/widgets/navigation/custom.sidebar.widget.dart` |
| Role guard | `lib/presentation/landing/landing.screen.dart` |
| Dashboard | `lib/presentation/dashboard/controllers/dashboard.controller.dart`, `lib/data/services/dashboard_service.dart` |
| Plans | `lib/presentation/planPricing/controllers/plan_pricing.controller.dart`, `lib/data/services/plan_pricing_service.dart` |
| Plan FAQs / comparison (backend) | `Subsyra_Backend/src/plans_pricing/content_services.py`, `content_defaults.py`, routes `/plans/faqs`, `/plans/feature-comparisons` |
| Subscriptions | `lib/presentation/subscriptions/controllers/subscriptions.controller.dart`, `lib/presentation/subscriptions/views/add_subscription.view.dart` |
| Subscriptions refund (admin) | `openIssueRefundFlow()` in `subscriptions.controller.dart`, `SubscriptionService.getPaymentRefunds()` / `issueRefund()` |
| Invoices | `lib/presentation/invoices/controllers/invoices.controller.dart`, `lib/data/services/invoice_service.dart` |
| Profile / Auth | `lib/presentation/profile/controllers/profile.controller.dart`, `lib/data/services/auth_service.dart` |
| Payments (mock) | `lib/presentation/payment/controllers/payment.controller.dart` |
| Login gaps | `lib/presentation/login/login.screen.dart` |

---

## Related docs

- `SESSION_RESTORE_INTEGRATION_PROMPT.md` — protected routes and session restore context.