import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { AddProjectDto, SetSkillsDto, UpdateProfileDto } from './dto/profile.dto';

const profileInclude = {
  skills: { include: { skill: true } },
  projects: true,
  user: { select: { id: true, email: true } },
} as const;

@Injectable()
export class ProfilesService {
  constructor(private prisma: PrismaService) {}

  async getByUserId(userId: string) {
    const profile = await this.prisma.profile.findUnique({
      where: { userId },
      include: profileInclude,
    });
    if (!profile) throw new NotFoundException('Profile not found');
    return this.shape(profile);
  }

  async update(userId: string, dto: UpdateProfileDto) {
    const profile = await this.prisma.profile.update({
      where: { userId },
      data: dto,
      include: profileInclude,
    });
    return this.shape(profile);
  }

  async setSkills(userId: string, dto: SetSkillsDto) {
    const profile = await this.prisma.profile.findUnique({ where: { userId } });
    if (!profile) throw new NotFoundException('Profile not found');

    // Upsert skills by name, then reset the join table.
    const skills = await Promise.all(
      dto.skills.map((name) =>
        this.prisma.skill.upsert({
          where: { name },
          create: { name },
          update: {},
        }),
      ),
    );

    await this.prisma.$transaction([
      this.prisma.profileSkill.deleteMany({ where: { profileId: profile.id } }),
      this.prisma.profileSkill.createMany({
        data: skills.map((s) => ({ profileId: profile.id, skillId: s.id })),
      }),
    ]);

    return this.getByUserId(userId);
  }

  async addProject(userId: string, dto: AddProjectDto) {
    const profile = await this.prisma.profile.findUnique({ where: { userId } });
    if (!profile) throw new NotFoundException('Profile not found');
    await this.prisma.project.create({
      data: { profileId: profile.id, ...dto },
    });
    return this.getByUserId(userId);
  }

  private shape(profile: any) {
    return {
      ...profile,
      skills: profile.skills.map((ps: any) => ({
        name: ps.skill.name,
        level: ps.level,
      })),
    };
  }
}
