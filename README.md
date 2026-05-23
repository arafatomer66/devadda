<div align="center">

# 🧑‍💻 DevAdda

### Where the dev community hangs out.

*Find collaborators · join local meetups · match for mentorship · share with builders.*

**আড্ডা** *(adda)* — the Bengali word for a relaxed gathering where people hang out and talk.
**DevAdda is the adda for developers.**

![Flutter](https://img.shields.io/badge/Flutter-3.38-02569B?logo=flutter&logoColor=white)
![NestJS](https://img.shields.io/badge/NestJS-10-E0234E?logo=nestjs&logoColor=white)
![Postgres](https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white)
![Prisma](https://img.shields.io/badge/Prisma-5-2D3748?logo=prisma&logoColor=white)
![TypeScript](https://img.shields.io/badge/TypeScript-5-3178C6?logo=typescript&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green)

</div>

---

## 📖 Table of contents

- [What is DevAdda?](#-what-is-devadda)
- [Features](#-features)
- [Screens](#-screens)
- [Tech stack](#-tech-stack)
- [Architecture](#-architecture)
- [Data model](#-data-model)
- [API reference](#-api-reference)
- [Project structure](#-project-structure)
- [Getting started](#-getting-started)
- [Seed data](#-seed-data)
- [Design system](#-design-system)
- [Roadmap](#-roadmap)
- [License](#-license)

---

## 🎯 What is DevAdda?

DevAdda rolls four ideas into one product for developers — built **Bangladesh-first** (Dhaka dev scene), designed to scale city by city:

| # | Idea | What it means |
|---|------|---------------|
| 1 | **Find collaborators** | Make a rich profile (skills, stack, projects, intents) and team up on side projects or startups. |
| 2 | **Local dev community** | Discover developers, meetups & hackathons near you — city-first. |
| 3 | **Dev social network** | A *"LinkedIn for builders"* — profiles, posts, project showcases, follows. |
| 4 | **Mentor / pair matching** | Get matched for mentorship or pair programming based on intent + skills + city. |

---

## ✨ Features

### The core loop (shipped ✅)
- **🔐 Auth** — email/password with JWT access + refresh tokens, bcrypt hashing.
- **👤 Profiles** — display name, headline, bio, avatar, **city**, links (GitHub / portfolio / LinkedIn), **skill tags** with levels, **projects**, and **intents** (what you're open to).
- **🧭 Discover** — search & filter developers by **skill**, **city**, **intent**, or free text; paginated.
- **🤝 Connections** — send a request → accept / decline. Accepting **unlocks a 1:1 chat**.
- **📰 Feed** — short posts (`Update` / `Looking for` / `Showcase`), with **likes** and **comments**.
- **📅 Events** — list upcoming meetups & hackathons, create your own, and **RSVP** (going / interested).

### Modeled & ready for Phase 2
- **➡️ Follows** — directional social graph (Twitter-style, separate from mutual connections).
- **🧑‍🏫 Mentor matches** — `MENTOR ↔ BE_MENTORED` pairing with topic + status.
- **💬 Conversations & messages** — 1:1 chat threads, auto-created on accepted connections.

---

## 📱 Screens

A polished, premium Flutter UI (light mode):

| Screen | Highlights |
|--------|-----------|
| **Login** | Full brand-gradient hero, floating orbs, glassy auth card, gradient CTA |
| **Discover** | Floating cards, gradient avatars, pill skill chips, emoji intent filters |
| **Feed** | Post cards, gradient FAB, compose sheet with segmented type picker, coral like |
| **Events** | Gradient date badges, attendee counts, soft RSVP buttons |
| **Profile** | Full-bleed gradient header, ringed avatar, sectioned skills/intents |

> Run the app (see [Getting started](#-getting-started)) to explore the seeded community of 80 developers.

---

## 🛠 Tech stack

| Layer | Technology |
|-------|-----------|
| **Mobile** | Flutter 3.38 · **GetX** (state, routing, DI) · Dio (HTTP) · GetStorage (token) · Google Fonts |
| **Backend** | **NestJS 10** (TypeScript) · Passport JWT · class-validator |
| **Database** | **PostgreSQL 16** · **Prisma 5** ORM |
| **Auth** | JWT access (15m) + refresh (7d), bcrypt |
| **Target** | Bangladesh dev community first (Dhaka), then wider |

---

## 🏗 Architecture

```
┌──────────────────────────┐         HTTPS / JSON         ┌──────────────────────────┐
│      Flutter app          │  ───────────────────────▶   │       NestJS API          │
│  (GetX MVC, Dio client)   │   Bearer JWT on every call   │   (modular controllers)   │
│                           │  ◀───────────────────────    │                           │
│  • InitialBinding (DI)    │                              │  Auth · Profiles ·        │
│  • ApiClient interceptor  │                              │  Discover · Connections · │
│    attaches token,        │                              │  Posts · Events           │
│    bounces 401 → /login   │                              │            │              │
└──────────────────────────┘                              │       PrismaService       │
                                                           └────────────┬─────────────┘
                                                                        │ SQL
                                                                ┌───────▼────────┐
                                                                │  PostgreSQL    │
                                                                └────────────────┘
```

**Mobile (GetX MVC):** each feature is a `Controller` (reactive state via `.obs`) + `Page` (view). A single `DevAddaApi` repository wraps all REST calls. `ApiClient` (Dio) injects the bearer token and redirects to login on `401`.

**Backend (NestJS modules):** one module per domain (`auth`, `profiles`, `discover`, `connections`, `posts`, `events`), each with a controller + service. A global `PrismaModule` exposes `PrismaService`. Routes are JWT-guarded except `auth/*`. Global prefix: `/api`.

---

## 🗄 Data model

Source of truth: [`backend/prisma/schema.prisma`](backend/prisma/schema.prisma) · rationale in [`docs/DATA_MODEL.md`](docs/DATA_MODEL.md).

```
User ─1:1─ Profile ─┬─< ProfileSkill >─ Skill
                    └─< Project

User ─< Connection >─ User       (mutual; PENDING → ACCEPTED, unlocks chat)
User ─< Follow >─ User           (directional social graph)
User ─< Post ─┬─< Comment
              └─< PostLike
User ─< Event ─< Rsvp
User ─< MentorMatch >─ User      (mentor ↔ mentee)
User ─< Conversation ─< Message  (1:1 chat)
```

**Key design choices**
- **Profile separate from User** — auth/identity vs. the public dev card; keeps Discover queries off the auth table.
- **Intents drive everything** — one `Intent[]` enum (`COLLABORATE`, `COFOUND`, `MENTOR`, `BE_MENTORED`, `PAIR`, `HIRE`, `JOB`) powers Discover filters *and* mentor matching.
- **Normalized skills** — shared `Skill` tag table + `ProfileSkill` join with a level; indexed for "find all Flutter devs in Dhaka".
- **Connection vs Follow** — Connection is mutual (unlocks chat); Follow is one-directional (feed). Both on purpose.
- **Chat is gated** — a `Conversation` is created only when a `Connection` is `ACCEPTED`, so the inbox can't be spammed.
- **City-first** — `Profile.city` and `Event.city` are indexed; the whole product is local-community-oriented.

---

## 🔌 API reference

Base URL: `http://localhost:3000/api` · all routes except `auth/*` require `Authorization: Bearer <accessToken>`.

### Auth
| Method | Endpoint | Body | Description |
|--------|----------|------|-------------|
| `POST` | `/auth/register` | `{ email, password, displayName }` | Create account + profile, returns tokens |
| `POST` | `/auth/login` | `{ email, password }` | Returns `{ accessToken, refreshToken, userId }` |

### Profiles
| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/profiles/me` | Current user's full profile |
| `PATCH` | `/profiles/me` | Update name, headline, bio, city, links, intents |
| `PUT` | `/profiles/me/skills` | Replace skills `{ skills: string[] }` (auto-created) |
| `POST` | `/profiles/me/projects` | Add a project |
| `GET` | `/profiles/:userId` | View any profile |

### Discover
| Method | Endpoint | Query params |
|--------|----------|--------------|
| `GET` | `/discover` | `skill`, `city`, `intent`, `q`, `take`, `skip` |

### Connections
| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/connections/request/:addresseeId` | Send a connection request |
| `POST` | `/connections/:id/accept` | Accept (creates conversation) |
| `POST` | `/connections/:id/decline` | Decline |
| `GET` | `/connections/pending` | Incoming pending requests |
| `GET` | `/connections` | My accepted connections |

### Posts / Feed
| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/posts` | Create a post `{ body, type? }` |
| `GET` | `/posts/feed` | Feed (paginated, with like/comment counts + `likedByMe`) |
| `POST` | `/posts/:id/like` | Toggle like |
| `POST` | `/posts/:id/comments` | Comment `{ body }` |
| `GET` | `/posts/:id/comments` | List comments |

### Events
| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/events` | Create an event |
| `GET` | `/events` | Upcoming events (optional `?city=`) |
| `POST` | `/events/:id/rsvp` | RSVP `{ status: GOING \| INTERESTED \| NOT_GOING }` |

<details>
<summary>Example: login + fetch feed with curl</summary>

```bash
TOKEN=$(curl -s -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"arafat@devadda.app","password":"password123"}' \
  | python3 -c "import sys,json;print(json.load(sys.stdin)['accessToken'])")

curl -s "http://localhost:3000/api/posts/feed" -H "Authorization: Bearer $TOKEN"
```
</details>

---

## 📂 Project structure

```
devadda/
├── backend/                      # NestJS API
│   ├── prisma/
│   │   ├── schema.prisma         # 15-table data model
│   │   └── seed.ts               # heavy seed (80 devs + activity)
│   └── src/
│       ├── main.ts               # bootstrap, /api prefix, CORS, validation
│       ├── app.module.ts
│       ├── prisma/               # global PrismaModule + service
│       ├── auth/                 # register/login, JWT strategy + guard
│       ├── profiles/             # dev card, skills, projects, intents
│       ├── discover/             # search & filter
│       ├── connections/          # request/accept/decline + conversation
│       ├── posts/                # feed, likes, comments
│       └── events/               # list/create/RSVP
│
├── mobile/                       # Flutter (GetX) app
│   └── lib/
│       ├── main.dart             # GetMaterialApp, initial route
│       └── app/
│           ├── core/             # ApiClient, TokenStore, theme, widgets, DI
│           ├── data/
│           │   ├── models/       # DevCard, Profile, FeedPost, DevEvent
│           │   └── services/     # AuthService, DevAddaApi
│           ├── modules/          # auth, home, discover, feed, events, profile
│           └── routes/           # app_routes, app_pages
│
└── docs/
    ├── DATA_MODEL.md             # schema rationale
    └── ROADMAP.md                # phased plan
```

---

## 🚀 Getting started

### Prerequisites
- Node.js ≥ 20, PostgreSQL ≥ 14, Flutter ≥ 3.10

### 1. Backend

```bash
cd backend
npm install
cp .env.example .env            # set DATABASE_URL + JWT secrets
createdb devadda                # or create the DB your way
npx prisma migrate dev          # apply migrations
npm run prisma:seed             # load the heavy seed (optional but recommended)
npm run start:dev               # → http://localhost:3000/api
```

### 2. Mobile

```bash
cd mobile
flutter pub get

# iOS simulator / desktop / web:
flutter run

# Android emulator (host is reachable at 10.0.2.2):
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api

# Quick demo in a browser:
flutter run -d chrome
```

> The API base URL defaults to `http://localhost:3000/api`. Override at runtime with `--dart-define=API_BASE_URL=...`.

---

## 🌱 Seed data

`npm run prisma:seed` wipes and regenerates a realistic Bangladesh dev community (deterministic — same data every run):

| Data | Count |
|------|-------|
| 👥 Developers | **80** (Dhaka, Chittagong, Sylhet, Khulna, …) |
| 🏷️ Skills / profile-skills | 37 / ~366 |
| 💼 Projects | ~96 |
| 🤝 Connections | ~310 (≈200 accepted) |
| 💬 Conversations / messages | ~200 / ~500 |
| ➡️ Follows | ~466 |
| 📝 Posts / likes / comments | ~113 / ~977 / ~243 |
| 📅 Events / RSVPs | 12 / ~214 |
| 🧑‍🏫 Mentor matches | ~30 |

**Log in with any seeded account / `password123`:**
- `arafat@devadda.app` · `nadia@devadda.app` · `tanvir@devadda.app`

---

## 🎨 Design system

A premium, reusable layer lives in `mobile/lib/app/core/`:

- **`theme.dart`** — brand palette (indigo → violet gradient, coral accent, slate ink), Plus Jakarta Sans (display) + Inter (body), soft layered shadows, themed inputs/buttons/nav.
- **`widgets.dart`** — `GradientAvatar` (deterministic per-name gradient + initials), `PremiumCard`, `GradientButton`, `SoftChip`, `SectionLabel`, `EmptyState`.

This keeps every screen visually consistent and new screens fast to build.

---

## 🗺 Roadmap

See [`docs/ROADMAP.md`](docs/ROADMAP.md) for the full plan.

- **Phase 1 — MVP (✅ done):** auth, profiles, discover, connections, feed, events.
- **Phase 2 — Community depth:** mentor/pair matching UI, follows + "people you may know", skill endorsements, project/team pages, push notifications, in-app chat screen.
- **Phase 3 — Scale & polish:** image uploads (S3), search infra (Postgres FTS → Meilisearch), admin/moderation dashboard, public SEO web profiles, dark mode.

**North star:** become the default *"where the Dhaka dev scene hangs out"* — then expand city by city.

---

## 📄 License

MIT © Omer Arafat

<div align="center">
<sub>Built with ❤️ for the Bangladesh dev community.</sub>
</div>
