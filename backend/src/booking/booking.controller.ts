import {
    Controller,
    Get,
    Post,
    Body,
    Patch,
    Param,
    UseGuards,
    Query,
    Request,
} from '@nestjs/common';
import { BookingService } from './booking.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';

@Controller('bookings')
export class BookingController {
    constructor(private readonly bookingService: BookingService) { }

    @Post()
    @UseGuards(JwtAuthGuard)
    create(@Body() createBookingDto: any, @Request() req) {
        const { businessId, tableName, date, ...data } = createBookingDto;
        return this.bookingService.create({
            ...data,
            date: new Date(date),
            user: { connect: { id: req.user.userId } },
            business: { connect: { id: businessId } },
            tableName: tableName,
        });
    }

    @Get('my')
    @UseGuards(JwtAuthGuard)
    findMy(@Request() req) {
        return this.bookingService.findAll({
            where: { userId: req.user.userId },
            include: { business: true },
        });
    }

    @Get('business/:id')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    findByBusiness(@Param('id') businessId: string) {
        return this.bookingService.findAll({
            where: { businessId },
            include: { user: true },
        });
    }

    @Get('my-business')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS)
    async findMyBusinessBookings(@Request() req) {
        return this.bookingService.findMyBusinessBookings(req.user.userId);
    }

    @Patch(':id/status')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    updateStatus(@Param('id') id: string, @Body('status') status: any) {
        return this.bookingService.updateStatus(id, status);
    }
}
