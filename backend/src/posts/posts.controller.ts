import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { AuthUser, CurrentUser } from '../auth/current-user.decorator';
import { PostsService } from './posts.service';
import { CreateCommentDto, CreatePostDto } from './dto/post.dto';

@Controller('posts')
@UseGuards(JwtAuthGuard)
export class PostsController {
  constructor(private posts: PostsService) {}

  @Post()
  create(@CurrentUser() user: AuthUser, @Body() dto: CreatePostDto) {
    return this.posts.create(user.userId, dto);
  }

  @Get('feed')
  feed(
    @CurrentUser() user: AuthUser,
    @Query('take') take?: string,
    @Query('skip') skip?: string,
  ) {
    return this.posts.feed(
      user.userId,
      take ? Number(take) : undefined,
      skip ? Number(skip) : undefined,
    );
  }

  @Post(':id/like')
  like(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.posts.toggleLike(user.userId, id);
  }

  @Post(':id/comments')
  comment(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: CreateCommentDto,
  ) {
    return this.posts.comment(user.userId, id, dto);
  }

  @Get(':id/comments')
  comments(@Param('id') id: string) {
    return this.posts.comments(id);
  }
}
