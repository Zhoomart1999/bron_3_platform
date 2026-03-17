import {
    Controller,
    Get,
    Post,
    Body,
    Patch,
    Param,
    Delete,
    UseGuards,
    Request,
    ForbiddenException,
} from '@nestjs/common';
import { StaffService } from './staff.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role, StaffRole } from '@prisma/client';
import { BusinessService } from '../business/business.service';

@Controller('staff')
@UseGuards(JwtAuthGuard, RolesGuard)
export class StaffController {
    constructor(
        private readonly staffService: StaffService,
        private readonly businessService: BusinessService,
    ) { }

    @Post()
    @Roles(Role.BUSINESS)
    async create(@Body() createStaffDto: any, @Request() req) {
        // Ensure the requester owns the business they are adding staff to
        const business = await this.businessService.findMyBusiness(req.user.userId);
        if (!business) {
            throw new ForbiddenException('You do not own a business');
        }
        return this.staffService.createStaff(business.id, createStaffDto);
    }

    @Get('my-staff')
    @Roles(Role.BUSINESS)
    async findAll(@Request() req) {
        const business = await this.businessService.findMyBusiness(req.user.userId);
        if (!business) {
            throw new ForbiddenException('You do not own a business');
        }
        return this.staffService.findByBusiness(business.id);
    }

    @Patch(':id/role')
    @Roles(Role.BUSINESS)
    async updateRole(@Param('id') id: string, @Body('role') role: StaffRole, @Request() req) {
        // Security check: ensure the staff belongs to the requester's business
        const business = await this.businessService.findMyBusiness(req.user.userId);
        if (!business) {
            throw new ForbiddenException('You do not own a business');
        }
        const staff = await this.staffService.findByBusiness(business.id);
        if (!staff.find(s => s.id === id)) {
            throw new ForbiddenException('Staff member does not belong to your business');
        }
        return this.staffService.updateStaffRole(id, role);
    }

    @Delete(':id')
    @Roles(Role.BUSINESS)
    async remove(@Param('id') id: string, @Request() req) {
        const business = await this.businessService.findMyBusiness(req.user.userId);
        if (!business) {
            throw new ForbiddenException('You do not own a business');
        }
        const staff = await this.staffService.findByBusiness(business.id);
        if (!staff.find(s => s.id === id)) {
            throw new ForbiddenException('Staff member does not belong to your business');
        }
        return this.staffService.removeStaff(id);
    }
}
