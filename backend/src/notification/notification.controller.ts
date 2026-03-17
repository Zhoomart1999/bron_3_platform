import { Controller, Get, Patch, Param, UseGuards, Request } from '@nestjs/common';
import { NotificationService } from './notification.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';

@Controller('notification')
export class NotificationController {
    constructor(private readonly notificationService: NotificationService) { }

    @UseGuards(JwtAuthGuard)
    @Get()
    findAll(@Request() req) {
        return this.notificationService.getUserNotifications(req.user.userId);
    }

    @UseGuards(JwtAuthGuard)
    @Patch(':id/read')
    markAsRead(@Param('id') id: string, @Request() req) {
        return this.notificationService.markAsRead(req.user.userId, id);
    }

    @UseGuards(JwtAuthGuard)
    @Patch('read-all')
    markAllAsRead(@Request() req) {
        return this.notificationService.markAllAsRead(req.user.userId);
    }
}
