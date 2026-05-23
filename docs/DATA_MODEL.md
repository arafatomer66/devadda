# DevAdda — Data Model

Source of truth: [`backend/prisma/schema.prisma`](../backend/prisma/schema.prisma).

## Entities at a glance

```
User ─1:1─ Profile ─┬─< ProfileSkill >─ Skill
                    └─< Project

User ─< Connection >─ User      (collab/connect requests, PENDING→ACCEPTED)
User ─< Follow >─ User          (directional social graph)
User ─< Post ─< Comment
            └─< PostLike
User ─< Event ─< Rsvp
User ─< MentorMatch >─ User     (mentor ↔ mentee)
User ─< Conversation ─< Message (1:1 chat, unlocked by accepted Connection)
```

## Design notes

- **Profile is separate from User.** `User` holds auth/identity; `Profile` holds the public-facing dev card. Lets us delete/anonymize without losing auth rows, and keeps Discover queries off the auth table.
- **Intents drive everything.** `Intent[]` on a profile (COLLABORATE, COFOUND, MENTOR, BE_MENTORED, PAIR, HIRE, JOB) powers Discover filters *and* mentor matching. One enum, many features.
- **Skills are normalized.** `Skill` is a shared tag table; `ProfileSkill` is the join with a `level`. Enables "find all Flutter devs in Dhaka" with an index on `skillId` + `Profile.city`.
- **Connection vs Follow.** Connection is mutual (needs acceptance, unlocks chat) — like LinkedIn. Follow is one-directional (feed) — like Twitter. Both exist on purpose.
- **Chat is gated.** A `Conversation` is only created once a `Connection` is `ACCEPTED`, so the inbox can't be spammed by strangers.
- **City-first.** `Profile.city` and `Event.city` are indexed because the whole product is local-community-oriented (Dhaka first).

## Matching (Phase 2)

Mentor/pair matching is a scored query, not ML to start:
`+intent overlap (MENTOR↔BE_MENTORED, PAIR↔PAIR) + shared skills + same city`.
`MentorMatch` records the result so both sides can accept/track it.
