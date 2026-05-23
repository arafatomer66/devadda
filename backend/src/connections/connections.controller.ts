import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  UseGuards,
} from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { AuthUser, CurrentUser } from '../auth/current-user.decorator';
import { ConnectionsService } from './connections.service';

@Controller('connections')
@UseGuards(JwtAuthGuard)
export class ConnectionsController {
  constructor(private connections: ConnectionsService) {}

  @Post('request/:addresseeId')
  request(
    @CurrentUser() user: AuthUser,
    @Param('addresseeId') addresseeId: string,
  ) {
    return this.connections.request(user.userId, addresseeId);
  }

  @Post(':id/accept')
  accept(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.connections.respond(user.userId, id, true);
  }

  @Post(':id/decline')
  decline(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.connections.respond(user.userId, id, false);
  }

  @Get('pending')
  pending(@CurrentUser() user: AuthUser) {
    return this.connections.pending(user.userId);
  }

  @Get()
  mine(@CurrentUser() user: AuthUser) {
    return this.connections.accepted(user.userId);
  }
}
