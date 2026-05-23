import { IsEnum, IsOptional, IsString, MaxLength } from 'class-validator';
import { PostType } from '@prisma/client';

export class CreatePostDto {
  @IsString() @MaxLength(2000)
  body: string;

  @IsOptional() @IsEnum(PostType)
  type?: PostType;
}

export class CreateCommentDto {
  @IsString() @MaxLength(1000)
  body: string;
}
