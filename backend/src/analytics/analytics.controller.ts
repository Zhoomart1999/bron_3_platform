import { Controller, Get, Param, UseGuards, Request } from '@nestjs/common';
import { AnalyticsService } from './analytics.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';

@Controller('analytics')
@UseGuards(JwtAuthGuard, RolesGuard)
export class AnalyticsController {
    constructor(private readonly analyticsService: AnalyticsService) { }

    @Get('dashboard-summary')
    @Roles(Role.BUSINESS)
    getDashboardSummary(@Request() req) {
        return this.analyticsService.getDashboardSummary(req.user.userId);
    }

    @Get('business/:id')
    @Roles(Role.BUSINESS, Role.ADMIN)
    getBusiness(@Param('id') id: string) {
        return this.analyticsService.getBusinessAnalytics(id);
    }

    @Get('platform')
    @Roles(Role.ADMIN)
    getPlatform() {
        return this.analyticsService.getPlatformAnalytics();
    }
}
