import {
    Controller,
    Get,
    Post,
    Body,
    Param,
    UseGuards,
    Request,
} from '@nestjs/common';
import { TicketService } from './ticket.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';

@Controller('tickets')
export class TicketController {
    constructor(private readonly ticketService: TicketService) { }

    @Get('my')
    @UseGuards(JwtAuthGuard)
    findMy(@Request() req) {
        return this.ticketService.findByUser(req.user.userId);
    }

    @Post('validate')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    validate(@Body('qrCode') qrCode: string) {
        return this.ticketService.validate(qrCode);
    }
}
