import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ConnectionStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class ConnectionsService {
  constructor(private prisma: PrismaService) {}

  async request(requesterId: string, addresseeId: string) {
    if (requesterId === addresseeId) {
      throw new BadRequestException('Cannot connect with yourself');
    }
    const target = await this.prisma.user.findUnique({
      where: { id: addresseeId },
    });
    if (!target) throw new NotFoundException('User not found');

    return this.prisma.connection.upsert({
      where: { requesterId_addresseeId: { requesterId, addresseeId } },
      create: { requesterId, addresseeId },
      update: {},
    });
  }

  async respond(
    userId: string,
    connectionId: string,
    accept: boolean,
  ) {
    const conn = await this.prisma.connection.findUnique({
      where: { id: connectionId },
    });
    if (!conn) throw new NotFoundException('Connection not found');
    if (conn.addresseeId !== userId) {
      throw new ForbiddenException('Only the addressee can respond');
    }

    const status = accept
      ? ConnectionStatus.ACCEPTED
      : ConnectionStatus.DECLINED;

    const updated = await this.prisma.connection.update({
      where: { id: connectionId },
      data: { status },
    });

    // Accepting unlocks a 1:1 conversation.
    if (accept) await this.ensureConversation(conn.requesterId, conn.addresseeId);

    return updated;
  }

  async pending(userId: string) {
    return this.prisma.connection.findMany({
      where: { addresseeId: userId, status: ConnectionStatus.PENDING },
      include: { requester: { include: { profile: true } } },
      orderBy: { createdAt: 'desc' },
    });
  }

  async accepted(userId: string) {
    return this.prisma.connection.findMany({
      where: {
        status: ConnectionStatus.ACCEPTED,
        OR: [{ requesterId: userId }, { addresseeId: userId }],
      },
      include: {
        requester: { include: { profile: true } },
        addressee: { include: { profile: true } },
      },
    });
  }

  private async ensureConversation(a: string, b: string) {
    const [userAId, userBId] = [a, b].sort();
    await this.prisma.conversation.upsert({
      where: { userAId_userBId: { userAId, userBId } },
      create: { userAId, userBId },
      update: {},
    });
  }
}
