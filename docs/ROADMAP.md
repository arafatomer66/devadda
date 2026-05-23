# DevAdda — Roadmap

## Phase 0 — Foundation ✅ (in progress)
- [x] Product README + data model
- [x] Prisma schema (Postgres)
- [ ] NestJS backend scaffold (auth + core modules)
- [ ] Flutter (GetX) app scaffold

## Phase 1 — MVP (the core loop)
- [ ] **Auth** — email/password, JWT access + refresh
- [ ] **Profile** — create/edit, skills, projects, intents, city
- [ ] **Discover** — search & filter devs by skill / stack / city / intent
- [ ] **Connect** — send request → accept/decline
- [ ] **Chat** — 1:1 messaging unlocked by accepted connection
- [ ] **Feed** — create post, list feed (following + city), like, comment
- [ ] **Events** — list, create, RSVP

## Phase 2 — Community depth
- [ ] **Mentor / pair matching** — scored suggestions, accept/track
- [ ] **Follows** — directional graph + "people you may know"
- [ ] **Skill endorsements** & lightweight reputation
- [ ] **Project / team pages** — recruit collaborators per project
- [ ] **Push notifications** (connections, messages, event reminders)

## Phase 3 — Scale & polish
- [ ] Image uploads (avatars, project shots) → S3
- [ ] Search infra (Postgres FTS → Meilisearch if needed)
- [ ] Admin dashboard (moderation, events curation)
- [ ] Web profiles (public, SEO) — share `devadda.app/u/<handle>`

## North star
Make it the default "where the Dhaka dev scene hangs out" — then expand city by city.
