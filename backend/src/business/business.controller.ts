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
    Request,
} from '@nestjs/common';
import { BusinessService } from './business.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';

@Controller('business')
export class BusinessController {
    constructor(private readonly businessService: BusinessService) { }

    @Post()
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    create(@Body() createBusinessDto: any, @Request() req) {
        return this.businessService.create({
            ...createBusinessDto,
            owner: { connect: { id: req.user.userId } },
        });
    }

    @Get('my')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS)
    findMyBusiness(@Request() req) {
        return this.businessService.findMyBusiness(req.user.userId);
    }

    @Get()
    findAll(
        @Query('city') city?: string,
        @Query('category') category?: string,
        @Query('search') search?: string,
    ) {
        const where: any = { approved: true };
        if (city) where.city = city;
        if (category) where.category = category;
        if (search) {
            where.OR = [
                { name: { contains: search, mode: 'insensitive' } },
                { description: { contains: search, mode: 'insensitive' } },
            ];
        }
        return this.businessService.findAll({ where });
    }

    @Get(':slug')
    findOne(@Param('slug') slug: string) {
        return this.businessService.findOne(slug);
    }

    @Patch(':id')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    update(@Param('id') id: string, @Body() updateBusinessDto: any) {
        return this.businessService.update(id, updateBusinessDto);
    }

    @Delete(':id')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.ADMIN)
    remove(@Param('id') id: string) {
        return this.businessService.remove(id);
    }

    // --- CATEGORY API ---
    @Post(':id/category')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    createCategory(@Param('id') businessId: string, @Body('name') name: string) {
        return this.businessService.createCategory(businessId, name);
    }

    @Patch('category/:id')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    updateCategory(@Param('id') id: string, @Body('name') name: string) {
        return this.businessService.updateCategory(id, name);
    }

    @Delete('category/:id')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    deleteCategory(@Param('id') id: string) {
        return this.businessService.deleteCategory(id);
    }

    // --- MENU ITEM API ---
    @Post('category/:categoryId/item')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    createMenuItem(@Param('categoryId') categoryId: string, @Body() body: any) {
        return this.businessService.createMenuItem(categoryId, body);
    }

    @Patch('item/:id')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    updateMenuItem(@Param('id') id: string, @Body() body: any) {
        return this.businessService.updateMenuItem(id, body);
    }

    @Delete('item/:id')
    @UseGuards(JwtAuthGuard, RolesGuard)
    @Roles(Role.BUSINESS, Role.ADMIN)
    deleteMenuItem(@Param('id') id: string) {
        return this.businessService.deleteMenuItem(id);
    }
}
