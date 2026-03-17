import { Controller, Get, Post, Body, Patch, Param, Delete, UseGuards, Request, ForbiddenException } from '@nestjs/common';
import { HallService } from './hall.service';
import { BusinessService } from '../business/business.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';

@Controller('hall')
@UseGuards(JwtAuthGuard, RolesGuard)
export class HallController {
    constructor(
        private readonly hallService: HallService,
        private readonly businessService: BusinessService,
    ) { }

    @Post()
    @Roles(Role.BUSINESS)
    async create(@Body() data: any, @Request() req) {
        const business = await this.businessService.findMyBusiness(req.user.userId);
        if (!business) throw new ForbiddenException('You do not own a business');

        return this.hallService.create({
            ...data,
            business: { connect: { id: business.id } },
        });
    }

    @Get('my-business')
    @Roles(Role.BUSINESS)
    async findAllMy(@Request() req) {
        const business = await this.businessService.findMyBusiness(req.user.userId);
        if (!business) throw new ForbiddenException('You do not own a business');

        return this.hallService.findAllByBusiness(business.id);
    }

    @Get(':id')
    async findOne(@Param('id') id: string) {
        return this.hallService.findOne(id);
    }

    @Patch(':id')
    @Roles(Role.BUSINESS)
    async update(@Param('id') id: string, @Body() data: any, @Request() req) {
        const business = await this.businessService.findMyBusiness(req.user.userId);
        if (!business) throw new ForbiddenException('You do not own a business');

        const hall = await this.hallService.findOne(id);
        if (!hall || hall.businessId !== business.id) {
            throw new ForbiddenException('You do not own this hall');
        }

        return this.hallService.update(id, data);
    }

    @Delete(':id')
    @Roles(Role.BUSINESS)
    async remove(@Param('id') id: string, @Request() req) {
        const business = await this.businessService.findMyBusiness(req.user.userId);
        if (!business) throw new ForbiddenException('You do not own a business');

        const hall = await this.hallService.findOne(id);
        if (!hall || hall.businessId !== business.id) {
            throw new ForbiddenException('You do not own this hall');
        }

        return this.hallService.remove(id);
    }

    // Special endpoint to get the "active" hall layout (or findOrCreate a default one)
    @Get('my-business/main')
    @Roles(Role.BUSINESS)
    async findMain(@Request() req) {
        const business = await this.businessService.findMyBusiness(req.user.userId);
        if (!business) throw new ForbiddenException('You do not own a business');

        return this.hallService.findOrCreateMainHall(business.id);
    }
}
