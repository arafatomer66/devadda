# DevAdda 👩‍💻🤝👨‍💻

> **আড্ডা** *(adda)* — the Bengali word for a relaxed gathering where people hang out and talk. **DevAdda is the adda for developers.**

A community platform where developers build a profile, discover other devs near them, find collaborators and co-founders, join local meetups and hackathons, and match for mentorship or pair programming.

It rolls four ideas into one product:

1. **Find collaborators** — make a profile (skills, stack, projects) and team up on side projects or startups.
2. **Local dev community** — discover developers, events, and hackathons near you (city-first, starting with the Dhaka 🇧🇩 scene).
3. **Dev social network** — a "LinkedIn for developers, but built for builders": profiles, posts, project showcases, follows.
4. **Mentor / pair matching** — get matched for mentorship or pair programming.

---

## The core loop (MVP)

| Step | Feature |
|------|---------|
| 1 | **Profile** — name, photo, bio, skill/stack tags, city, links (GitHub, portfolio), "open to" intents |
| 2 | **Discover** — search & filter devs by skill, stack, city, and intent |
| 3 | **Connect** — send a connection/collab request → chat once accepted |
| 4 | **Feed** — short posts: "looking for a Flutter dev", project showcases, "anyone at X meetup?" |
| 5 | **Events** — list local meetups & hackathons, RSVP |

**Phase 2:** mentor/pair matching algorithm, project & team pages, notifications, skill endorsements, reputation.

---

## Stack

| Layer | Tech |
|-------|------|
| Mobile | **Flutter** + **GetX** (state, routing, DI) |
| Backend | **NestJS** (TypeScript) |
| Database | **PostgreSQL** + **Prisma** ORM |
| Auth | JWT (access + refresh) |
| Target | Bangladesh dev community first (Dhaka), then wider |

## Repo layout

```
devadda/
├── backend/      NestJS API (Prisma + Postgres)
├── mobile/       Flutter (GetX) app
├── docs/         Spec, data model, roadmap
└── README.md
```

## Getting started

```bash
# Backend
cd backend
npm install
cp .env.example .env        # set DATABASE_URL + JWT secrets
npx prisma migrate dev
npm run start:dev           # http://localhost:3000

# Mobile
cd mobile
flutter pub get
flutter run
```

## Status

🚧 Early MVP — see [`docs/ROADMAP.md`](docs/ROADMAP.md) and [`docs/DATA_MODEL.md`](docs/DATA_MODEL.md).
