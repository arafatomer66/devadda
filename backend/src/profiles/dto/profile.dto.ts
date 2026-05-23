import {
  IsArray,
  IsEnum,
  IsOptional,
  IsString,
  IsUrl,
  MaxLength,
} from 'class-validator';
import { Intent } from '@prisma/client';

export class UpdateProfileDto {
  @IsOptional() @IsString() @MaxLength(80)
  displayName?: string;

  @IsOptional() @IsString() @MaxLength(120)
  headline?: string;

  @IsOptional() @IsString() @MaxLength(1000)
  bio?: string;

  @IsOptional() @IsString()
  city?: string;

  @IsOptional() @IsString()
  country?: string;

  @IsOptional() @IsUrl()
  githubUrl?: string;

  @IsOptional() @IsUrl()
  portfolioUrl?: string;

  @IsOptional() @IsUrl()
  linkedinUrl?: string;

  @IsOptional() @IsString()
  avatarUrl?: string;

  @IsOptional()
  @IsArray()
  @IsEnum(Intent, { each: true })
  intents?: Intent[];
}

export class SetSkillsDto {
  @IsArray()
  @IsString({ each: true })
  skills: string[]; // skill names; created if missing
}

export class AddProjectDto {
  @IsString() @MaxLength(120)
  title: string;

  @IsOptional() @IsString() @MaxLength(500)
  description?: string;

  @IsOptional() @IsUrl()
  repoUrl?: string;

  @IsOptional() @IsUrl()
  liveUrl?: string;
}
