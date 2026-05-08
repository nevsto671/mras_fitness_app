# Fitness App — Design Spec

This document captures high-fidelity wireframe decisions, component notes, and UX rationale for each panel. Updated progressively as screens are designed.

---

## Panel 1: Superadmin web dashboard

### Overview

The superadmin panel is a web-only dashboard. It is the business control layer — not a daily-use tool, but one that needs to surface critical actions (trainer approvals, flagged content, churn signals) immediately on load.

**Design direction:** Clean, data-forward, flat surfaces. Dark sidebar for persistent navigation context. Light main content area for readability at a glance.

---

### Layout structure

```
┌─────────────────────────────────────────────────┐
│  Sidebar (168px)  │  Topbar                      │
│                   ├─────────────────────────────-│
│  - Brand / logo   │  Content area                │
│  - Nav items      │  (Dashboard or Users view)   │
│  - Admin profile  │                              │
└───────────────────┴──────────────────────────────┘
```

- Sidebar is 168px fixed, uses `background-secondary` with a right border
- Topbar holds page title, global search, notification bell, and admin avatar
- Content area switches between views via sidebar nav — no page reload

---

### Sidebar navigation

| Section | Items |
|---|---|
| Overview | Dashboard, Users (badge for pending approvals), Revenue, Analytics |
| Platform | Moderation, Notifications, Support, Audit log |
| Config | Subscriptions, Settings |

**Key decision:** Pending trainer approvals surface as a red badge on the Users nav item. This is the highest-stakes action a superadmin takes — it should be impossible to miss on every load.

---

### Dashboard view

#### Metric cards (4-up grid)

| Metric | Value | Delta signal |
|---|---|---|
| MRR | $12,840 | +8.2% vs last month (green) |
| Active clients | 247 | +14 this week (green) |
| Active trainers | 31 | 2 pending approval (amber warning) |
| Churn rate | 3.1% | -0.4% vs last month (green — lower is better) |

**Note on churn delta:** Churn rate going down is positive. The delta uses a downward arrow with green color — semantic accuracy matters more than directional consistency with the other cards.

#### Pending trainer approvals card

- Shows all trainers awaiting approval with name, specialty, and days since application
- Approve and Reject buttons inline per row
- "View all users →" shortcut to the Users view filtered to pending

**Rationale:** Trainer approval is gated — no client can be assigned to an unapproved trainer. Surfacing it on the dashboard prevents it from getting buried in the Users table.

#### Recent activity feed

Chronological list of platform events:
- New client signups
- Subscription renewals and cancellations
- Trainer approvals
- Flagged content alerts

Each item has a colored dot (green = positive, blue = neutral, amber = attention, gray = churn/loss) for fast scanning without reading every line.

#### MRR bar chart

- 6-month rolling view
- Simple vertical bar chart, no grid lines, value labels above each bar
- Current month bar is full opacity; prior months fade slightly to draw the eye forward

---

### User management view

#### Filter tabs

| Tab | Count | Notes |
|---|---|---|
| All users | 278 | Default view |
| Trainers | 31 | Filters to trainer role only |
| Clients | 247 | Filters to client role only |
| Pending approval | 2 | Amber styling, badge count — critical action |

#### User table columns

| Column | Width | Notes |
|---|---|---|
| User (avatar + name + email) | 36% | Avatar uses initials + role-color background |
| Role | 14% | Pill badge — purple for trainer, blue for client |
| Status | 14% | Pill badge — green active, amber pending, red suspended |
| Joined | 15% | Short date format |
| Actions | 21% | Context-sensitive — pending gets Approve/Reject; active gets View/Suspend |

**Key decision:** Actions are context-sensitive per row status. A pending trainer never sees a Suspend button — only Approve/Reject. An active user never sees an Approve button. This prevents accidental destructive actions.

#### Status color system

| Status | Color | Meaning |
|---|---|---|
| Active | Green | Fully onboarded, subscription active |
| Pending | Amber | Trainer awaiting approval, or client in onboarding |
| Suspended | Red | Admin action — access revoked |

---

### Component decisions

- **Avatar initials:** All user avatars use 2-letter initials + role-color background. No profile photo upload required at MVP — reduces scope and privacy surface area.
- **Table layout:** `table-layout: fixed` with explicit column widths to prevent overflow at 680px viewport.
- **Pagination:** Simple prev/next with row count — no complex pagination needed at MVP scale.
- **Search:** Global search in topbar (future: searches users, trainers, activity). Filter search on Users view scoped to that table only.

---

## Panel 2: Trainer web dashboard

*— In progress —*

---

## Panel 3: Client mobile app

*— In progress —*

---

## Pricing model — trainer-led billing

### Summary

Clients use the platform free. Trainers pay $9.99/month base + $1.99/month per additional client added beyond the first.

### Screens this affects

| Screen | Change |
|---|---|
| Trainer signup / onboarding | Add billing step — card capture, show pricing clearly |
| Trainer settings → billing | Show current client count, monthly cost, next invoice, seat management |
| Superadmin revenue dashboard | Reframe metrics around trainer billing, not client subscriptions |
| Client onboarding | Remove all payment screens — client joins free |
| Trainer roster | Show billing cost implication when adding a new client |

### Trainer billing settings screen

Key components:
- Current plan summary: base fee + seat count + total monthly cost
- Live cost calculator: "You currently have N clients — your next bill is $X"
- Seat list: each active client shown as a billable seat with option to remove
- Payment method management
- Invoice history
- Cancel / downgrade flow with clear consequences

### Add client confirmation (new design pattern)

When a trainer adds a new client past the first, show a confirmation modal:

> "Adding [Client Name] will increase your monthly bill by $1.99 (from $X.XX to $X.XX). Your next invoice reflects this change."

This is a trust-building moment — transparency about billing changes prevents surprise churn.

### Client onboarding (updated)

Remove all references to payment, subscriptions, or pricing. The client flow is:
1. Accept invite link from trainer
2. Create account (email + password)
3. Complete onboarding questionnaire (goals, experience, equipment, restrictions)
4. Today view — done

No card required, no pricing screen, no trial language.

---

## Panel 3: Client mobile app

### Screen 1 — Onboarding flow (7 steps)

**Design principle:** The client onboarding should feel like a welcome, not a form. The trainer's name and face appear on the very first screen — the relationship is the product from moment one. Every step is ordered by emotional investment, not data completeness.

**No payment screen anywhere in this flow.** Client joins free.

---

#### Step 1 — Invite accept

The entry point is a deep link from the trainer (SMS or email invite).

Key elements:
- Trainer avatar (initials) + name prominent at top — "Derek Mills invited you to train"
- Three value props shown as a compact list: track workouts, stay connected with trainer, free for you always
- "Free for you — always" displayed in green — removes billing hesitation before account creation
- Single CTA: "Accept invite"
- No credit card prompt, no pricing language

**Design decision:** Leading with the trainer's identity rather than the app brand builds immediate trust. The client is joining because of their trainer, not because of the platform.

---

#### Step 2 — Account creation

Fields: Full name, Email, Password (min 8 chars)

- Progress bar appears from this step onward (6 segments, one per remaining step)
- Terms & Privacy Policy note below CTA — not a blocking checkbox
- No phone number, no date of birth, no profile photo — minimum viable account

**Design decision:** Every extra field at this stage increases drop-off. Name + email + password is the floor.

---

#### Step 3 — Primary goal (single select)

Options presented as tappable cards with icon, title, and one-line description:

| Option | Description |
|---|---|
| Lose weight | Fat loss and body recomposition |
| Build muscle | Hypertrophy and strength gains |
| Get stronger | Powerlifting and performance |
| Get fit | General health and conditioning |

- Card taps to selected state (blue fill, blue text)
- One selection only — trainer uses this to frame the initial plan

---

#### Step 4 — Experience level (single select)

| Option | Description |
|---|---|
| Beginner | Less than 1 year of consistent training |
| Intermediate | 1–3 years, know the basics |
| Advanced | 3+ years, comfortable with complex lifts |

Sub-heading: "Be honest — there's no wrong answer." Reduces anxiety about appearing inexperienced.

---

#### Step 5 — Equipment + injuries

Two sections on one screen to keep step count low:

**Equipment (multi-select chips):**
Full gym, Dumbbells, Barbells, Kettlebells, Resistance bands, Pull-up bar, Cables / machines, No equipment

**Injuries / restrictions (optional free text):**
Placeholder: "e.g. bad knees, lower back pain, shoulder injury… (optional)"
- Marked optional explicitly — clients skip it if irrelevant
- Free text rather than a checklist — injury descriptions need nuance

**Design decision:** Combining equipment and injuries in one step avoids a dedicated "health concerns" screen that can feel clinical or intimidating.

---

#### Step 6 — Schedule preferences

Three sub-sections:

**Preferred training days** — 7-day pill row (M T W T F S S), multi-select tap
**Session length** — single-select chips: 30 min, 45 min, 60 min, 75+ min
**Preferred time** — single-select chips: Early morning, Morning, Afternoon, Evening, Flexible

**Design decision:** Days are shown as a compact 7-pill row rather than a list — faster to tap, takes less vertical space, feels more like a calendar.

---

#### Step 7 — Welcome confirmation

Elements:
- Large green checkmark icon
- Personalised headline: "You're all set, [First name]!"
- Expectation-setting copy: trainer has been notified and will build the first plan; client gets a push notification when it's ready
- Profile summary card showing: Goal, Experience, Equipment, Training days — confirms what was captured
- CTA: "Go to my dashboard" — takes client to Today view (empty state until trainer assigns a plan)

**Design decision:** The summary card serves two purposes — it confirms the data was received correctly, and it signals to the client that the trainer will see exactly this. Creates a sense of accountability from the first session.

---

#### Onboarding UX rules

- Maximum 7 steps — every step beyond this meaningfully increases drop-off
- Progress bar visible from step 2 onward — not on the invite screen (would feel premature)
- Back navigation always available — no trapping
- All selections persist if client navigates back — never lose progress
- Single primary CTA per screen — no competing actions
- No step should require more than 30 seconds to complete
- Entire flow should be completable in under 3 minutes

---

### Screen 2 — Today view + workout execution

*— In progress —*

---

### Screen 3 — Weekly check-in

*— In progress —*

---

### Screen 4 — Progress dashboard

*— In progress —*

---

## MRAS.AI — Brand design system

### Core palette

```
Background base:    #0D0D0D
Surface primary:    #161616
Surface elevated:   #1E1E1E
Surface border:     #2A2A2A
Text primary:       #FFFFFF
Text secondary:     #A0A0A0
Text tertiary:      #5A5A5A

M — Movement:       #E5FF3A  (yellow-green neon)
R — Recovery:       #3AFFEB  (cyan neon)
A — Accountability: #AB3AFF  (purple neon)
S — Strength:       #FF6B3A  (orange neon)
```

### Typography rules

| Use | Style |
|---|---|
| Screen titles / hero headings | Bold condensed, 28–36px, white |
| Section labels / category tags | Uppercase, tracked (0.08em), 11px, pillar color |
| Body / description text | Regular, 14–15px, text-secondary |
| Metric values / stats | Bold, 22–32px, white or pillar color |
| Button labels | Medium, 14px, uppercase tracked |

### Pillar color usage rules

Pillar colors are ACCENTS — never large background fills on mobile screens.

| Context | Usage |
|---|---|
| Section label | `color: #E5FF3A` (M) on dark background |
| Tag / pill | `border: 1px solid #3AFFEB`, text `#3AFFEB` |
| Active nav tab | Bottom border `#AB3AFF`, icon `#AB3AFF` |
| CTA button | `background: #E5FF3A`, `color: #0D0D0D` (dark text on bright fill) |
| Progress bar | Fill `#FF6B3A` on dark track |
| Card accent border | `border-left: 2px solid #AB3AFF` |

### Panel design split

| Panel | Mode | Rationale |
|---|---|---|
| Client iOS app | Dark-first (`#0D0D0D` base) | Brand-forward, performance feel, high-frequency daily use |
| Trainer web | Light with MRAS accents | Operational tool, data-dense, easier to read at desk |
| Superadmin web | Light with MRAS accents | Business dashboard — clarity over brand |

### Bottom navigation (client app — 4 tabs)

| Tab | Icon | Pillar | Color |
|---|---|---|---|
| Train | Dumbbell | M — Movement | `#E5FF3A` |
| Recover | Moon / heart | R — Recovery | `#3AFFEB` |
| Coach | Message / person | A — Accountability | `#AB3AFF` |
| Progress | Trending up | S — Strength | `#FF6B3A` |

The four nav tabs ARE the four pillars. Every screen in the app lives inside one of these four domains.

### Motion / interaction principles
- Transitions: fast (150–200ms), ease-out — performance app, not luxury
- Active states: pillar color glow (1–2px box shadow, 20% opacity) on selected elements
- Loading: skeleton screens using `#1E1E1E` on `#161616` — no spinners
- Haptic feedback: light impact on workout set completion, medium on PR achievement
