import { PrismaClient, Intent } from '@prisma/client';
import * as bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  const passwordHash = await bcrypt.hash('password123', 10);

  const devs = [
    {
      email: 'arafat@devadda.app',
      displayName: 'Omer Arafat',
      headline: 'Flutter + NestJS • building side projects',
      city: 'Dhaka',
      intents: [Intent.COLLABORATE, Intent.MENTOR],
      skills: ['Flutter', 'GetX', 'NestJS', 'Postgres'],
    },
    {
      email: 'nadia@devadda.app',
      displayName: 'Nadia Rahman',
      headline: 'Frontend engineer • Angular & design systems',
      city: 'Dhaka',
      intents: [Intent.COLLABORATE, Intent.BE_MENTORED],
      skills: ['Angular', 'TypeScript', 'Figma'],
    },
    {
      email: 'tanvir@devadda.app',
      displayName: 'Tanvir Hasan',
      headline: 'Backend dev • looking for a co-founder',
      city: 'Chittagong',
      intents: [Intent.COFOUND, Intent.PAIR],
      skills: ['Go', 'Postgres', 'Redis'],
    },
  ];

  for (const d of devs) {
    const skills = await Promise.all(
      d.skills.map((name) =>
        prisma.skill.upsert({ where: { name }, create: { name }, update: {} }),
      ),
    );
    await prisma.user.upsert({
      where: { email: d.email },
      update: {},
      create: {
        email: d.email,
        passwordHash,
        profile: {
          create: {
            displayName: d.displayName,
            headline: d.headline,
            city: d.city,
            intents: d.intents,
            skills: {
              create: skills.map((s) => ({ skillId: s.id })),
            },
          },
        },
      },
    });
  }

  // A sample meetup
  const host = await prisma.user.findUnique({
    where: { email: 'arafat@devadda.app' },
  });
  if (host) {
    await prisma.event.create({
      data: {
        hostId: host.id,
        title: 'Dhaka Flutter Meetup #1',
        description: 'Lightning talks + adda. All levels welcome.',
        city: 'Dhaka',
        venue: 'Banani',
        startsAt: new Date(Date.now() + 7 * 24 * 3600 * 1000),
        isOnline: false,
      },
    });
  }

  console.log('Seeded DevAdda 🌱 — login with any seeded email / password123');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
