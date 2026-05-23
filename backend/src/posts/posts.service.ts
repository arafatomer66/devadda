import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateCommentDto, CreatePostDto } from './dto/post.dto';

@Injectable()
export class PostsService {
  constructor(private prisma: PrismaService) {}

  create(authorId: string, dto: CreatePostDto) {
    return this.prisma.post.create({
      data: { authorId, body: dto.body, type: dto.type ?? 'UPDATE' },
    });
  }

  async feed(currentUserId: string, take = 20, skip = 0) {
    const posts = await this.prisma.post.findMany({
      take: Math.min(take, 50),
      skip,
      orderBy: { createdAt: 'desc' },
      include: {
        author: { include: { profile: true } },
        _count: { select: { likes: true, comments: true } },
        likes: { where: { userId: currentUserId }, select: { userId: true } },
      },
    });
    return posts.map((p) => ({
      id: p.id,
      body: p.body,
      type: p.type,
      createdAt: p.createdAt,
      author: {
        userId: p.authorId,
        displayName: p.author.profile?.displayName,
        avatarUrl: p.author.profile?.avatarUrl,
        headline: p.author.profile?.headline,
      },
      likeCount: p._count.likes,
      commentCount: p._count.comments,
      likedByMe: p.likes.length > 0,
    }));
  }

  async toggleLike(userId: string, postId: string) {
    const existing = await this.prisma.postLike.findUnique({
      where: { postId_userId: { postId, userId } },
    });
    if (existing) {
      await this.prisma.postLike.delete({
        where: { postId_userId: { postId, userId } },
      });
      return { liked: false };
    }
    await this.prisma.postLike.create({ data: { postId, userId } });
    return { liked: true };
  }

  comment(userId: string, postId: string, dto: CreateCommentDto) {
    return this.prisma.comment.create({
      data: { postId, authorId: userId, body: dto.body },
    });
  }

  comments(postId: string) {
    return this.prisma.comment.findMany({
      where: { postId },
      orderBy: { createdAt: 'asc' },
      include: { author: { include: { profile: true } } },
    });
  }
}
