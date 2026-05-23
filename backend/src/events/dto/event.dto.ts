import {
  IsBoolean,
  IsDateString,
  IsEnum,
  IsOptional,
  IsString,
  IsUrl,
  MaxLength,
} from 'class-validator';
import { RsvpStatus } from '@prisma/client';

export class CreateEventDto {
  @IsString() @MaxLength(140)
  title: string;

  @IsOptional() @IsString() @MaxLength(2000)
  description?: string;

  @IsString()
  city: string;

  @IsOptional() @IsString()
  venue?: string;

  @IsDateString()
  startsAt: string;

  @IsOptional() @IsDateString()
  endsAt?: string;

  @IsOptional() @IsBoolean()
  isOnline?: boolean;

  @IsOptional() @IsUrl()
  url?: string;
}

export class RsvpDto {
  @IsEnum(RsvpStatus)
  status: RsvpStatus;
}
