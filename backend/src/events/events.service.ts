import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateEventDto, RsvpDto } from './dto/event.dto';

@Injectable()
export class EventsService {
  constructor(private prisma: PrismaService) {}

  create(hostId: string, dto: CreateEventDto) {
    return this.prisma.event.create({
      data: {
        hostId,
        title: dto.title,
        description: dto.description,
        city: dto.city,
        venue: dto.venue,
        startsAt: new Date(dto.startsAt),
        endsAt: dto.endsAt ? new Date(dto.endsAt) : null,
        isOnline: dto.isOnline ?? false,
        url: dto.url,
      },
    });
  }

  async list(city?: string) {
    const events = await this.prisma.event.findMany({
      where: {
        startsAt: { gte: new Date() },
        ...(city ? { city: { equals: city, mode: 'insensitive' } } : {}),
      },
      orderBy: { startsAt: 'asc' },
      include: {
        host: { include: { profile: true } },
        _count: { select: { rsvps: true } },
      },
    });
    return events.map((e) => ({
      ...e,
      goingCount: e._count.rsvps,
    }));
  }

  rsvp(userId: string, eventId: string, dto: RsvpDto) {
    return this.prisma.rsvp.upsert({
      where: { eventId_userId: { eventId, userId } },
      create: { eventId, userId, status: dto.status },
      update: { status: dto.status },
    });
  }
}
