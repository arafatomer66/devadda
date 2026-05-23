import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import { Intent } from '@prisma/client';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { AuthUser, CurrentUser } from '../auth/current-user.decorator';
import { DiscoverService } from './discover.service';

@Controller('discover')
@UseGuards(JwtAuthGuard)
export class DiscoverController {
  constructor(private discover: DiscoverService) {}

  @Get()
  search(
    @CurrentUser() user: AuthUser,
    @Query('skill') skill?: string,
    @Query('city') city?: string,
    @Query('intent') intent?: Intent,
    @Query('q') q?: string,
    @Query('take') take?: string,
    @Query('skip') skip?: string,
  ) {
    return this.discover.search(user.userId, {
      skill,
      city,
      intent,
      q,
      take: take ? Number(take) : undefined,
      skip: skip ? Number(skip) : undefined,
    });
  }
}
