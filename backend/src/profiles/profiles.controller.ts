import {
  Body,
  Controller,
  Get,
  Param,
  Patch,
  Post,
  Put,
  UseGuards,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { AuthUser, CurrentUser } from '../auth/current-user.decorator';
import { ProfilesService } from './profiles.service';
import { AddProjectDto, SetSkillsDto, UpdateProfileDto } from './dto/profile.dto';

@Controller('profiles')
@UseGuards(JwtAuthGuard)
export class ProfilesController {
  constructor(private profiles: ProfilesService) {}

  @Get('me')
  me(@CurrentUser() user: AuthUser) {
    return this.profiles.getByUserId(user.userId);
  }

  @Patch('me')
  update(@CurrentUser() user: AuthUser, @Body() dto: UpdateProfileDto) {
    return this.profiles.update(user.userId, dto);
  }

  @Put('me/skills')
  setSkills(@CurrentUser() user: AuthUser, @Body() dto: SetSkillsDto) {
    return this.profiles.setSkills(user.userId, dto);
  }

  @Post('me/projects')
  addProject(@CurrentUser() user: AuthUser, @Body() dto: AddProjectDto) {
    return this.profiles.addProject(user.userId, dto);
  }

  @Get(':userId')
  byId(@Param('userId') userId: string) {
    return this.profiles.getByUserId(userId);
  }
}
