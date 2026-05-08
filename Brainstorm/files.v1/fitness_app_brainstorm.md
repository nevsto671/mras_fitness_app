# Fitness App Brainstorm — B2C Mobile Platform

## Overview

A three-panel mobile fitness platform (Superadmin, Trainer, Client) built around one core principle: **the relationship between trainer and client is the product.** Everything else supports the coaching loop.

**Business model:** B2C — sell subscriptions directly to fitness clients  
**Status:** Pure ideation — nothing built yet  
**Primary blocker:** Feature scope / what to build first

---

## The Core Coaching Loop

Every feature decision should serve this loop:

```
Trainer assigns plan → Client follows plan → Client logs progress → Trainer reviews → Trainer adjusts
                                    ↑                                                         |
                                    └──────────────── (repeat weekly) ───────────────────────┘
```

**Supporting systems (run across all steps):**
- Push notifications — workout reminders, check-in reminders, missed session flags, adherence alerts
- In-app messaging — trainer-client accountability, plan questions, motivation, check-in replies
- Weekly check-in — the heartbeat of the coaching relationship; client submits weight, mood, sleep, soreness, photos; trainer reviews and adjusts

---

## Role Responsibilities

### Superadmin (business control layer)
- User and trainer management (create, suspend, approve)
- Trainer approval flow before they can onboard clients
- Revenue dashboard — subscriptions, churn, payouts
- Subscription plan and pricing management
- Content moderation — flagged messages, reported users, media review
- Audit logs for sensitive data access
- Platform-wide notification management

### Trainer (coaching workspace — web-first, mobile companion)
- Client roster with adherence status, alerts, and last activity
- Plan builder — weekly calendar grid, drag-and-drop, template library
- Exercise library — search by muscle group, equipment, difficulty; custom uploads
- Check-in review — weight delta, mood, sleep, photos, voice/video note replies
- Client alerts — missed workouts, low adherence, no check-in, rapid weight changes
- Calendar for session scheduling and consultations

### Client (mobile-first — must be simple and habit-forming)
- Today view — one screen showing workout, habits, messages, check-in status
- Workout execution — step-by-step with video demo, timers, set/rep logging, substitutions
- Weekly check-in — weight, mood, sleep, soreness, energy, compliance notes, photos
- Trainer chat — real-time messaging with media support
- Progress dashboard — weight chart, PRs, photo comparisons, completion heatmap

---

## Screen Map

Priority tiers: **P0** = must ship at launch · **P1** = strong differentiator · **P2** = advanced/later

### Client Screens (mobile-first)

| Screen | Priority | Key UX Notes |
|---|---|---|
| Today view | P0 | Single most important screen. Shows workout, trainer messages, check-in reminder, habits. Zero hunting. |
| Workout execution | P0 | Step through exercises one by one. Video demo, rest timer, auto-fill last session weight, one-tap set complete. |
| Weekly check-in | P0 | Feel like a conversation, not a form. Prompt weight → mood → sleep → soreness → photos. Under 3 minutes. |
| Trainer chat | P0 | Real-time, media upload, read receipts. Push notification on new message. Optional: voice note recording. |
| Progress dashboard | P1 | Weight chart, PR history, body measurements, photo timeline side-by-side, completion heatmap. Make it feel rewarding. |
| Nutrition | P1 | Don't fight MyFitnessPal. Trainer sets macro targets, client logs compliance (not full food diary). Simple progress bars. |
| Wearable sync | P2 | Apple Health / Google Fit for steps, sleep, HR. Garmin/Oura/Whoop for HRV. Auto-populates check-in form. |
| Goals & achievements | P2 | Keep tasteful — streak milestones, first PR, 4-week completion. Avoid cheap gamification. |

### Trainer Screens (web-first, mobile companion later)

| Screen | Priority | Key UX Notes |
|---|---|---|
| Client roster | P0 | Table view with adherence %, last workout, check-in status, alerts. Sort by "needs attention." |
| Plan builder | P0 | Weekly calendar grid. Drag exercises into days. Clone weeks. Copy plan across clients. Template library sidebar. |
| Check-in review | P0 | All weekly check-ins in one view. Weight delta, mood, sleep score, photo thumbnail. Tap to expand and reply with voice note. |
| Calendar | P1 | Session scheduling, consultation bookings, check-in due dates. Integrate with Calendly or Google Calendar. |
| Exercise library | P1 | Searchable by muscle group, equipment, difficulty. Video demo + coaching cues per exercise. Custom trainer uploads. |
| Template marketplace | P2 | Save programs as reusable or sellable templates. Platform revenue share. Future monetization unlock. |

### Superadmin Screens (web dashboard only)

| Screen | Priority | Key UX Notes |
|---|---|---|
| User management | P0 | Filter by role. Trainer approval flow with credential review. Suspend/ban. View profiles and activity. |
| Revenue dashboard | P0 | MRR, ARR, new subs, churn rate, avg revenue per trainer, payout history. Stripe webhook integration. |
| Platform analytics | P1 | DAU/MAU, workout completion rate, check-in submission rate, retention cohorts. Key: 30/60/90-day retention. |
| Moderation | P1 | Flagged content queue, reported users, audit log showing sensitive data access. |

---

## MVP Feature Scope — What to Build First

### P0: Launch-critical (ship nothing else until these are done)

1. Authentication and RBAC (superadmin, trainer, client)
2. Trainer creates client profile + onboarding questionnaire
3. Plan builder — trainer creates and assigns workouts
4. Today view — client sees exactly what to do today
5. Workout execution — client steps through and logs workout
6. Weekly check-in — client submits, trainer reviews and replies
7. 1:1 messaging — trainer-client chat with media
8. Stripe subscription — one plan to start
9. Superadmin — user list, trainer approval, basic revenue view

### Features to defer past MVP

| Feature | Why |
|---|---|
| AI workout suggestions | Clients don't trust AI over their trainer early on |
| Full nutrition logging | Clients abandon it fast; macro compliance tracking is enough |
| Community / leaderboards | High moderation cost, low ROI before you have volume |
| Wearable integrations | Complex, high maintenance surface area |
| In-app video calls | A Zoom link is fine for MVP |
| Trainer marketplace | Requires demand on both sides; solve supply first |

---

## Data Model

### Core entities

**Identity domain**

| Entity | Key Fields |
|---|---|
| Users | id, email, role, created_at, status, stripe_customer_id |
| TrainerProfiles | user_id (FK), bio, specialties, approved_at, tier |
| ClientProfiles | user_id (FK), goals, experience_level, injuries, equipment |
| TrainerClientAssignments | trainer_id, client_id, assigned_at, status (active/paused) |

**Coaching domain**

| Entity | Key Fields |
|---|---|
| WorkoutPlans | trainer_id, client_id, name, goal_type, start_date, duration_weeks |
| Workouts | plan_id (FK), day_of_week, week_num, notes, order |
| Exercises | name, muscle_groups, equipment, video_url, sets, reps, rpe, rest_sec |
| WorkoutLogs | workout_id, client_id, completed_at, duration_min, sets_json, notes |
| CheckIns | client_id, week_num, weight, mood, sleep, soreness, energy, notes |
| ProgressPhotos | client_id, checkin_id, signed_url, taken_at, angle (front/side/back) |
| Measurements | client_id, recorded_at, weight_kg, body_fat_pct, waist, chest, hips |
| Messages | sender_id, receiver_id, body, media_url, sent_at, read_at |

**Operations domain**

| Entity | Key Fields |
|---|---|
| Subscriptions | client_id, trainer_id, plan_id, status, stripe_sub_id, period_end |
| Notifications | user_id, type, payload_json, sent_at, read_at |
| AuditLogs | actor_id, action, target_type, target_id, metadata_json, ts |

### Architecture rules

- Strict RBAC from day one — trainer access scoped to assigned clients only via TrainerClientAssignments
- ProgressPhotos must use signed URLs with a private S3 bucket — never public URLs
- Audit logs required for any access to sensitive client profile fields
- Encrypt sensitive data at rest (weight, photos, body measurements, health conditions)
- Let users export and delete their data — build consent flows early

---

## Tech Stack

| Layer | Primary Pick | Alternatives | Notes |
|---|---|---|---|
| Mobile app | React Native | Flutter | React Native if team knows JS. Flutter for smoother animations. |
| Web dashboard | SvelteKit / Next.js | Vue 3 | Trainer + admin panels are web-first. SvelteKit is fast to build. |
| Backend API | .NET 8 | NestJS | Maps directly to your InfraSage/Finbuckle background. |
| Database | PostgreSQL | TimescaleDB | TimescaleDB extension for time-series workout log analytics. |
| Realtime / chat | Stream Chat | Supabase Realtime | Stream Chat is the easiest drop-in for polished chat. |
| File storage | Cloudflare R2 | AWS S3 | R2 has no egress fees. Private bucket + signed URL generation on API side. |
| Payments | Stripe Billing | — | Stripe Connect for trainer payouts when expanding to marketplace. |
| Push notifications | Firebase Cloud Messaging | APNs | FCM handles Android + iOS in one SDK. |
| Analytics | PostHog | Mixpanel | PostHog is open-source and self-hostable — fits homelab stack. |
| Infra / hosting | Docker Compose (dev) + K3s/ArgoCD (prod) | — | Same GitOps pattern as GeniePicks. No new tooling needed. |

---

## Differentiation Strategy

### Where you can win vs. TrueCoach / Trainerize / MyFitnessPal

- **Better check-in UX** — most apps treat it as a form, not a conversation
- **Trainer reply quality** — voice/video note replies back to clients feel premium
- **Smarter today view** — one screen that removes all friction from starting a workout
- **Progress photo comparison** — side-by-side is almost always poorly executed in existing apps
- **Workout execution feel** — most apps have clunky timers and poor logging UX
- **Alert system** — trainers proactively notified of low adherence and missed workouts
- **Flexible program taxonomy** — tag by goal, style, experience, equipment, and restrictions vs. one hardcoded category

### Where not to fight (yet)

- Full nutrition logging — MyFitnessPal's food database took years to build
- AI-generated workouts — trust problem early on
- Community / social features — high moderation cost, low ROI before scale
- Wearable integrations — complex maintenance surface
- In-app video calls — Zoom link works fine for MVP
- Trainer marketplace — requires demand on both sides

---

## Business Model Decision: Trainer-Specific vs. Marketplace

This is the most important decision to make before building. It shapes growth model, pricing, churn strategy, and MVP complexity.

| | Trainer-Specific | Marketplace |
|---|---|---|
| **How clients are acquired** | Trainer brings their own clients | Platform acquires clients, matches to trainers |
| **Pricing control** | Trainer sets their own rate | Platform sets tiers |
| **Churn risk** | Client may leave if trainer leaves | Client stays on platform |
| **Quality control** | Hard to enforce consistently | Superadmin can moderate |
| **MVP complexity** | Simpler | Significantly more complex |
| **Growth model** | Trainer-led growth | Platform-led growth |
| **Recommended for** | First launch | After reaching critical mass |

**Recommendation:** Start trainer-specific. Trainers are motivated to bring their own clients, the MVP is simpler, and you can evolve into a marketplace once you have volume on both sides.

---

## Fitness Category Strategy

### Launch with these five (P0)

1. Weight loss / body transformation
2. Muscle gain / bodybuilding
3. Strength training / powerlifting
4. General fitness (beginner-friendly)
5. Home workouts (bodyweight / minimal equipment)

### Expand once you have real trainer usage data (P1)

- Mobility and flexibility
- HIIT / conditioning
- Athletic performance / sport-specific

### Future specialized verticals (P2)

- Yoga / Pilates
- Postpartum fitness
- Senior fitness
- Contest prep
- Military / first responder prep
- Adaptive fitness

### Recommended program taxonomy

Each program should be tagged across multiple dimensions rather than assigned a single hardcoded category:

- **Primary goal** — fat loss, muscle gain, strength, endurance, mobility, health
- **Training style** — strength, HIIT, bodybuilding, yoga, cardio, sport performance
- **Experience level** — beginner, intermediate, advanced
- **Location** — gym, home, outdoor, hybrid
- **Equipment** — none, dumbbells, barbells, machines, bands, kettlebells
- **Intensity** — low, moderate, high
- **Restrictions** — knee-friendly, back-friendly, pregnancy-safe, injury-aware

Example: *"Beginner fat-loss program, home-based, dumbbells only, low-impact, knee-friendly."*

---

## Privacy and Health Data Principles

Fitness apps collect highly sensitive personal data — weight, photos, body measurements, injuries, health conditions, and biometrics. Treat this as high-sensitivity data from day one.

- Encrypt sensitive data at rest
- Use signed URLs for all progress photos — never expose public bucket URLs
- Add clear consent flows at onboarding
- Let users export and delete their own data (GDPR readiness)
- Trainer access strictly scoped to their assigned clients only
- Log all access to sensitive client profiles in AuditLogs
- Avoid anything resembling medical advice without proper disclaimers

---

*Document generated during ideation session — B2C fitness platform, trainer-led coaching loop model.*

---

## Pricing model update — trainer-led billing

### Model

Clients pay nothing. Trainers and coaches are the paying customers.

| Tier | Cost |
|---|---|
| Base (trainer account) | $9.99 / month |
| Each additional client | $1.99 / month |

**Example billing scenarios:**

| Clients | Monthly cost | Annual cost |
|---|---|---|
| 1 | $9.99 | $119.88 |
| 5 | $9.99 + (4 × $1.99) = $17.95 | $215.40 |
| 10 | $9.99 + (9 × $1.99) = $27.90 | $334.80 |
| 20 | $9.99 + (19 × $1.99) = $47.80 | $573.60 |
| 50 | $9.99 + (49 × $1.99) = $107.50 | $1,290.00 |

### Why this model works

- Zero friction for client acquisition — clients join free, no payment screen blocking onboarding
- Trainers are motivated to use the platform because they're paying for it
- Revenue scales naturally with trainer success — more clients = more revenue for platform
- Incentive alignment — platform wants trainers to grow their client roster
- Trainers can price their coaching independently of the platform fee

### Impact on architecture

- Subscriptions entity ties to trainer, not client
- Client accounts are free — no Stripe customer ID required on ClientProfile
- Trainer billing triggered when a new TrainerClientAssignment is created (client added)
- Billing reduced when TrainerClientAssignment is deactivated (client removed or churns)
- Superadmin revenue dashboard shows revenue per trainer, not per client
- Metered billing via Stripe — base subscription + per-seat add-ons

### Stripe implementation notes

- Trainer base plan: flat $9.99/month recurring subscription
- Additional clients: Stripe metered billing or per-seat add-on items on the subscription
- When trainer adds client: increment seat count via Stripe Subscription Item quantity update
- When trainer removes client: decrement seat count at end of billing period
- Grace period recommendation: trainer retains access for 7 days if payment fails before suspension
- Free trial recommendation: 14-day free trial for new trainers (no card required) to reduce signup friction

### Superadmin revenue metrics (updated)

| Metric | Definition |
|---|---|
| MRR | Sum of all active trainer subscriptions (base + seats) |
| ARPT | Average revenue per trainer |
| Active trainers | Trainers with active billing |
| Avg clients per trainer | Total active client assignments ÷ active trainers |
| Seat expansion rate | % of trainers who added clients month over month |
| Trainer churn | Trainers who cancelled — this is the primary churn metric |

### Key business insight

Trainer churn is far more damaging than client churn under this model. Losing one trainer with 20 clients costs ~$47.80/month. Losing one client costs $1.99/month. All retention strategy should prioritize trainer satisfaction and trainer growth.

---

## Brand identity — MRAS.AI

### Name
**MRAS.AI** — the platform name. The `.AI` badge signals future AI-powered features without overpromising at MVP.

### The four pillars
Each letter maps directly to a coaching domain and carries its own color across the entire product:

| Pillar | Hex | Domain | App feature mapping |
|---|---|---|---|
| **M** — Movement | `#E5FF3A` | Training, activity, workouts | Workout execution, plans, exercise library |
| **R** — Recovery | `#3AFFEB` | Rest, sleep, soreness, check-ins | Weekly check-in, rest days, sleep tracking |
| **A** — Accountability | `#AB3AFF` | Trainer-client bond, adherence | Messaging, check-in review, adherence alerts |
| **S** — Strength | `#FF6B3A` | Progress, PRs, body composition | Progress dashboard, measurements, milestones |

### Design language
- **Mode:** Dark-first. Near-black base (`#0D0D0D`), dark surface (`#161616`), elevated surface (`#1E1E1E`)
- **Accent use:** Pillar neons are used for highlights, tags, CTAs, and semantic indicators — never as background fills on large surfaces
- **Typography:** Bold condensed sans for headings (matching wordmark weight). Clean regular weight for body. Uppercase spaced tracking for category labels (MOVEMENT, RECOVERY etc.)
- **Aesthetic:** Apparel / minimal — performance brand feel, not clinical health app
- **Panel split:** Client mobile app = dark-mode MRAS brand. Trainer + admin web panels = lighter operational surface, MRAS accents only.

### Color semantic rules
- Use M (yellow-green) for anything workout or movement related
- Use R (cyan) for anything recovery, rest, or check-in related  
- Use A (purple) for anything accountability, messaging, or trainer-client related
- Use S (orange) for anything strength, PR, or progress related
- White text on dark background for primary content
- Pillar colors as text/border accents, not large background fills
