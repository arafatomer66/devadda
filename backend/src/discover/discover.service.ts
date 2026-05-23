import { Injectable } from '@nestjs/common';
import { Intent, Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

export interface DiscoverQuery {
  skill?: string;
  city?: string;
  intent?: Intent;
  q?: string; // free text on name/headline
  take?: number;
  skip?: number;
}

@Injectable()
export class DiscoverService {
  constructor(private prisma: PrismaService) {}

  async search(currentUserId: string, query: DiscoverQuery) {
    const where: Prisma.ProfileWhereInput = {
      userId: { not: currentUserId },
    };

    if (query.city) where.city = { equals: query.city, mode: 'insensitive' };
    if (query.intent) where.intents = { has: query.intent };
    if (query.skill) {
      where.skills = {
        some: { skill: { name: { equals: query.skill, mode: 'insensitive' } } },
      };
    }
    if (query.q) {
      where.OR = [
        { displayName: { contains: query.q, mode: 'insensitive' } },
        { headline: { contains: query.q, mode: 'insensitive' } },
      ];
    }

    const take = Math.min(query.take ?? 20, 50);
    const profiles = await this.prisma.profile.findMany({
      where,
      take,
      skip: query.skip ?? 0,
      orderBy: { updatedAt: 'desc' },
      include: { skills: { include: { skill: true } } },
    });

    return profiles.map((p) => ({
      userId: p.userId,
      displayName: p.displayName,
      headline: p.headline,
      avatarUrl: p.avatarUrl,
      city: p.city,
      intents: p.intents,
      skills: p.skills.map((ps) => ps.skill.name),
    }));
  }
}
