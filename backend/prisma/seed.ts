import {
  PrismaClient,
  Intent,
  SkillLevel,
  PostType,
  ConnectionStatus,
  RsvpStatus,
  MatchStatus,
} from '@prisma/client';
import * as bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

// ── Deterministic PRNG so reseeds are reproducible ──────────────────
let _seed = 1337;
function rng(): number {
  _seed = (_seed * 1103515245 + 12345) & 0x7fffffff;
  return _seed / 0x7fffffff;
}
const pick = <T>(arr: T[]): T => arr[Math.floor(rng() * arr.length)];
const sample = <T>(arr: T[], n: number): T[] => {
  const copy = [...arr];
  const out: T[] = [];
  while (out.length < n && copy.length) {
    out.push(copy.splice(Math.floor(rng() * copy.length), 1)[0]);
  }
  return out;
};
const chance = (p: number) => rng() < p;

// ── Reference data ──────────────────────────────────────────────────
const CITIES = [
  'Dhaka', 'Dhaka', 'Dhaka', 'Dhaka', // weighted toward Dhaka
  'Chittagong', 'Chittagong',
  'Sylhet', 'Khulna', 'Rajshahi', 'Rangpur',
  'Barishal', 'Cumilla', 'Mymensingh', 'Narayanganj',
];

const FIRST = [
  'Arafat', 'Nadia', 'Tanvir', 'Rakib', 'Sadia', 'Imran', 'Farzana', 'Sabbir',
  'Mehjabin', 'Naimur', 'Sumaiya', 'Tahmid', 'Rifat', 'Anika', 'Shakib',
  'Tasnim', 'Fahim', 'Nusrat', 'Adnan', 'Sharmin', 'Mahmud', 'Jannatul',
  'Rezaul', 'Lamia', 'Hasib', 'Maliha', 'Rasel', 'Nafisa', 'Sajid', 'Ishrat',
  'Tareq', 'Sumona', 'Asif', 'Rumana', 'Mizan', 'Tonima', 'Saif', 'Promi',
  'Nayeem', 'Oishi', 'Riyad', 'Tisha', 'Zahid', 'Mim', 'Arif', 'Suborna',
  'Tamim', 'Rupa', 'Sohel', 'Borna',
];
const LAST = [
  'Rahman', 'Hasan', 'Islam', 'Ahmed', 'Chowdhury', 'Khan', 'Akter', 'Hossain',
  'Karim', 'Sultana', 'Mahmud', 'Alam', 'Siddique', 'Bhuiyan', 'Talukder',
  'Mollah', 'Sarker', 'Das', 'Roy', 'Haque',
];

const SKILLS: Record<string, string[]> = {
  language: ['Dart', 'TypeScript', 'JavaScript', 'Python', 'Go', 'Java', 'Kotlin', 'Swift', 'PHP', 'Rust', 'C#', 'Ruby'],
  framework: ['Flutter', 'GetX', 'React', 'Angular', 'Vue', 'NestJS', 'Express', 'Next.js', 'Laravel', 'Spring Boot', 'Django', 'FastAPI', 'React Native'],
  tool: ['Postgres', 'MySQL', 'MongoDB', 'Redis', 'Docker', 'Kubernetes', 'AWS', 'GraphQL', 'Firebase', 'Kafka', 'Figma', 'Git'],
};
const ALL_SKILLS = Object.entries(SKILLS).flatMap(([cat, names]) =>
  names.map((name) => ({ name, category: cat })),
);

const ROLES = [
  'Flutter developer', 'Frontend engineer', 'Backend developer',
  'Full-stack developer', 'Mobile developer', 'DevOps engineer',
  'Product engineer', 'Software engineer', 'UI/UX-minded dev', 'ML engineer',
];
const HEADLINE_TAILS = [
  'building side projects', 'open to collaborate', 'looking for a co-founder',
  'into clean architecture', 'loves shipping fast', 'BD dev community regular',
  'mentoring juniors', 'exploring AI apps', 'freelance + side hustles',
  'learning in public',
];

const PROJECT_TITLES = [
  'Tiffin subscription app', 'Open-source rate limiter', 'Bkash payment SDK',
  'Dhaka bus tracker', 'Markdown note-taking app', 'E-commerce starter kit',
  'Habit tracker', 'Realtime chat demo', 'Recipe sharing platform',
  'Personal finance dashboard', 'URL shortener', 'Job board for BD devs',
  'Weather PWA', 'Pomodoro timer', 'Kanban board clone',
];

const POSTS_UPDATE = [
  'Shipped a new feature today — feels great 🚀',
  'Anyone else loving GetX for state management in Flutter?',
  'Finally cracked a nasty Postgres N+1 query. Indexes are magic.',
  'Hot take: TypeScript everywhere makes refactors painless.',
  'Spent the weekend learning Rust. My brain hurts but in a good way.',
  'Refactored 2k lines down to 600. Deleting code > writing code.',
  'Just deployed my first NestJS service to AWS. CI/CD is addictive.',
  'Reminder: write the README first. Future you will thank you.',
];
const POSTS_LOOKING = [
  'Looking for a Flutter dev to team up on a side project. DM me!',
  'Need a backend partner (Node/Nest) for a fintech idea. Dhaka preferred.',
  'Searching for a co-founder — non-technical founder with a clear vision.',
  'Anyone up for pair programming this week? Working on a Next.js app.',
  'Looking for a designer to collaborate on an open-source UI kit.',
  'Want a mentor for system design interviews. Willing to trade Flutter help.',
];
const POSTS_SHOWCASE = [
  'Launched my weekend project: a tiffin subscription app for Dhaka 🍱',
  'Open-sourced my rate limiter — would love feedback! Link in profile.',
  'Built a realtime chat demo with WebSockets. Smooth 60fps on mobile.',
  'My habit tracker hit 100 users today. Small wins matter ✨',
  'Made a Dhaka bus tracker PWA. Offline-first with service workers.',
];
const COMMENTS = [
  'This is awesome! 🔥', 'Nice work 👏', 'Count me in!', 'Following this.',
  'How did you handle auth?', 'Love it.', 'Same experience here.',
  'Great share, thanks!', 'DMing you now.', 'Clean approach 👌',
];

const EVENTS = [
  { title: 'Dhaka Flutter Meetup', venue: 'Banani', city: 'Dhaka' },
  { title: 'NestJS & Node Night', venue: 'Gulshan', city: 'Dhaka' },
  { title: 'BD Startup Hackathon 2026', venue: 'Bashundhara', city: 'Dhaka' },
  { title: 'React Bangladesh Conf', venue: 'ICCB', city: 'Dhaka' },
  { title: 'Women in Tech BD', venue: 'Dhanmondi', city: 'Dhaka' },
  { title: 'Chittagong DevOps Meetup', venue: 'Agrabad', city: 'Chittagong' },
  { title: 'AI Builders Dhaka', venue: 'Mohakhali', city: 'Dhaka' },
  { title: 'Open Source Saturday', venue: 'Online', city: 'Dhaka' },
  { title: 'Sylhet Coders Adda', venue: 'Zindabazar', city: 'Sylhet' },
  { title: 'Rust BD Study Group', venue: 'Online', city: 'Dhaka' },
  { title: 'Postgres Performance Workshop', venue: 'Uttara', city: 'Dhaka' },
  { title: 'Khulna Tech Talk', venue: 'KUET', city: 'Khulna' },
];

async function main() {
  console.log('🧹 Clearing existing data…');
  await prisma.message.deleteMany();
  await prisma.conversation.deleteMany();
  await prisma.rsvp.deleteMany();
  await prisma.event.deleteMany();
  await prisma.postLike.deleteMany();
  await prisma.comment.deleteMany();
  await prisma.post.deleteMany();
  await prisma.mentorMatch.deleteMany();
  await prisma.follow.deleteMany();
  await prisma.connection.deleteMany();
  await prisma.profileSkill.deleteMany();
  await prisma.project.deleteMany();
  await prisma.profile.deleteMany();
  await prisma.user.deleteMany();
  await prisma.skill.deleteMany();

  const passwordHash = await bcrypt.hash('password123', 10);

  // ── Skills ──
  console.log('🏷️  Seeding skills…');
  await prisma.skill.createMany({ data: ALL_SKILLS });
  const skills = await prisma.skill.findMany();
  const skillId = (name: string) => skills.find((s) => s.name === name)!.id;

  // ── Users ──
  const USER_COUNT = 80;
  console.log(`👥 Seeding ${USER_COUNT} developers…`);

  // Three fixed accounts so logins in docs keep working.
  const fixed = [
    { first: 'Omer', last: 'Arafat', email: 'arafat@devadda.app', city: 'Dhaka' },
    { first: 'Nadia', last: 'Rahman', email: 'nadia@devadda.app', city: 'Dhaka' },
    { first: 'Tanvir', last: 'Hasan', email: 'tanvir@devadda.app', city: 'Chittagong' },
  ];

  const userIds: string[] = [];
  const intentsByUser: Record<string, Intent[]> = {};
  const intentValues = Object.values(Intent);
  const levels = Object.values(SkillLevel);

  for (let i = 0; i < USER_COUNT; i++) {
    let first: string, last: string, email: string, city: string;
    if (i < fixed.length) {
      ({ first, last, email, city } = fixed[i]);
    } else {
      first = pick(FIRST);
      last = pick(LAST);
      email = `${first}.${last}.${i}`.toLowerCase() + '@devadda.app';
      city = pick(CITIES);
    }

    const intents = sample(intentValues, 1 + Math.floor(rng() * 3));
    const userSkills = sample(
      ALL_SKILLS.map((s) => s.name),
      3 + Math.floor(rng() * 4),
    );
    const headline = `${pick(ROLES)} • ${pick(HEADLINE_TAILS)}`;

    const user = await prisma.user.create({
      data: {
        email,
        passwordHash,
        profile: {
          create: {
            displayName: `${first} ${last}`,
            headline,
            bio: chance(0.6)
              ? `${pick(ROLES)} based in ${city}. ${pick(HEADLINE_TAILS)}.`
              : null,
            city,
            githubUrl: chance(0.7)
              ? `https://github.com/${first.toLowerCase()}${i}`
              : null,
            intents,
            skills: {
              create: userSkills.map((name) => ({
                skillId: skillId(name),
                level: pick(levels),
              })),
            },
            projects: {
              create: sample(PROJECT_TITLES, Math.floor(rng() * 3)).map((t) => ({
                title: t,
                description: 'A side project I built to learn and ship.',
                repoUrl: `https://github.com/${first.toLowerCase()}/${t
                  .toLowerCase()
                  .replace(/[^a-z]+/g, '-')}`,
              })),
            },
          },
        },
      },
    });
    userIds.push(user.id);
    intentsByUser[user.id] = intents;
  }

  // ── Connections (+ conversations for accepted) ──
  console.log('🤝 Seeding connections & chats…');
  const connPairs = new Set<string>();
  let convoCount = 0;
  for (const requesterId of userIds) {
    const targets = sample(userIds.filter((id) => id !== requesterId), 2 + Math.floor(rng() * 5));
    for (const addresseeId of targets) {
      const key = [requesterId, addresseeId].sort().join(':');
      if (connPairs.has(key)) continue;
      connPairs.add(key);

      const accepted = chance(0.65);
      await prisma.connection.create({
        data: {
          requesterId,
          addresseeId,
          status: accepted ? ConnectionStatus.ACCEPTED : ConnectionStatus.PENDING,
        },
      });

      if (accepted) {
        const [userAId, userBId] = [requesterId, addresseeId].sort();
        const convo = await prisma.conversation.create({
          data: { userAId, userBId },
        });
        convoCount++;
        const msgs = 1 + Math.floor(rng() * 4);
        for (let m = 0; m < msgs; m++) {
          await prisma.message.create({
            data: {
              conversationId: convo.id,
              senderId: chance(0.5) ? userAId : userBId,
              body: pick([
                'Hey! Loved your profile, want to collaborate?',
                'Sure, let’s hop on a call this week.',
                'What stack are you using?',
                'I’m free Saturday, works for you?',
                'Awesome, sending you the repo link.',
                'Thanks for connecting 🙌',
              ]),
            },
          });
        }
      }
    }
  }

  // ── Follows ──
  console.log('➡️  Seeding follows…');
  const followPairs = new Set<string>();
  for (const followerId of userIds) {
    for (const followingId of sample(userIds.filter((id) => id !== followerId), 3 + Math.floor(rng() * 6))) {
      const key = `${followerId}:${followingId}`;
      if (followPairs.has(key)) continue;
      followPairs.add(key);
      await prisma.follow.create({ data: { followerId, followingId } });
    }
  }

  // ── Posts (+ likes & comments) ──
  console.log('📝 Seeding posts, likes & comments…');
  const postIds: string[] = [];
  for (const authorId of userIds) {
    const n = Math.floor(rng() * 4); // 0–3 posts each
    for (let p = 0; p < n; p++) {
      const r = rng();
      const [type, body] =
        r < 0.5
          ? [PostType.UPDATE, pick(POSTS_UPDATE)]
          : r < 0.8
            ? [PostType.LOOKING_FOR, pick(POSTS_LOOKING)]
            : [PostType.SHOWCASE, pick(POSTS_SHOWCASE)];
      const post = await prisma.post.create({
        data: { authorId, type, body },
      });
      postIds.push(post.id);

      // Likes
      const likers = sample(userIds, Math.floor(rng() * 18));
      if (likers.length) {
        await prisma.postLike.createMany({
          data: likers.map((userId) => ({ postId: post.id, userId })),
          skipDuplicates: true,
        });
      }
      // Comments
      const commenters = sample(userIds, Math.floor(rng() * 5));
      for (const cId of commenters) {
        await prisma.comment.create({
          data: { postId: post.id, authorId: cId, body: pick(COMMENTS) },
        });
      }
    }
  }

  // ── Events (+ RSVPs) ──
  console.log('📅 Seeding events & RSVPs…');
  const now = Date.now();
  let eventCount = 0;
  for (let e = 0; e < EVENTS.length; e++) {
    const tmpl = EVENTS[e];
    const daysOut = 2 + Math.floor(rng() * 60);
    const event = await prisma.event.create({
      data: {
        hostId: pick(userIds),
        title: `${tmpl.title} #${1 + Math.floor(rng() * 5)}`,
        description: 'Talks, demos, and adda. All experience levels welcome.',
        city: tmpl.city,
        venue: tmpl.venue,
        isOnline: tmpl.venue === 'Online',
        startsAt: new Date(now + daysOut * 24 * 3600 * 1000),
        endsAt: new Date(now + daysOut * 24 * 3600 * 1000 + 3 * 3600 * 1000),
      },
    });
    eventCount++;
    const goers = sample(userIds, 5 + Math.floor(rng() * 30));
    await prisma.rsvp.createMany({
      data: goers.map((userId) => ({
        eventId: event.id,
        userId,
        status: chance(0.75) ? RsvpStatus.GOING : RsvpStatus.INTERESTED,
      })),
      skipDuplicates: true,
    });
  }

  // ── Mentor matches ──
  console.log('🧑‍🏫 Seeding mentor matches…');
  const mentors = userIds.filter((id) => intentsByUser[id].includes(Intent.MENTOR));
  const mentees = userIds.filter((id) => intentsByUser[id].includes(Intent.BE_MENTORED));
  const matchPairs = new Set<string>();
  let matchCount = 0;
  for (const menteeId of mentees) {
    for (const mentorId of sample(mentors.filter((m) => m !== menteeId), 1 + Math.floor(rng() * 2))) {
      const key = `${mentorId}:${menteeId}`;
      if (matchPairs.has(key)) continue;
      matchPairs.add(key);
      await prisma.mentorMatch.create({
        data: {
          mentorId,
          menteeId,
          topic: pick(['Flutter', 'System design', 'Career', 'Backend', 'DSA']),
          status: chance(0.5) ? MatchStatus.ACTIVE : MatchStatus.PENDING,
        },
      });
      matchCount++;
    }
  }

  // ── Summary ──
  const counts = {
    users: userIds.length,
    skills: skills.length,
    connections: connPairs.size,
    conversations: convoCount,
    follows: followPairs.size,
    posts: postIds.length,
    events: eventCount,
    mentorMatches: matchCount,
  };
  console.log('\n✅ Heavy seed complete:');
  console.table(counts);
  console.log('🔑 Login with any seeded email / password123');
  console.log('   e.g. arafat@devadda.app, nadia@devadda.app, tanvir@devadda.app');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
