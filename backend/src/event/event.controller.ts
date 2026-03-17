import {
    Controller,
    Get,
    Post,
    Body,
    Patch,
    Param,
    Delete,
    UseGuards,
    Query,
} from '@nestjs/common';
import { EventService } from './event.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';

@Controller('events')
export class EventController {
    constructor(private readonly eventService: EventService) { }

    @Post()
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    create(@Body() createEventDto: any) {
        const { businessId, ...data } = createEventDto;
        return this.eventService.create({
            ...data,
            business: { connect: { id: businessId } },
        });
    }

    @Get()
    findAll(@Query('businessId') businessId?: string) {
        const where: any = {};
        if (businessId) where.businessId = businessId;
        return this.eventService.findAll({ where, orderBy: { date: 'asc' } });
    }

    @Get(':id')
    findOne(@Param('id') id: string) {
        return this.eventService.findOne(id);
    }

    @Patch(':id')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    update(@Param('id') id: string, @Body() updateEventDto: any) {
        return this.eventService.update(id, updateEventDto);
    }

    @Delete(':id')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    remove(@Param('id') id: string) {
        return this.eventService.remove(id);
    }
}
