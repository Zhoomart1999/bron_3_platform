import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma.service';
import { Business, Prisma } from '@prisma/client';

@Injectable()
export class BusinessService {
    constructor(private prisma: PrismaService) { }

    async create(data: Prisma.BusinessCreateInput): Promise<Business> {
        return this.prisma.business.create({
            data,
        });
    }

    async findAll(params: {
        skip?: number;
        take?: number;
        cursor?: Prisma.BusinessWhereUniqueInput;
        where?: Prisma.BusinessWhereInput;
        orderBy?: Prisma.BusinessOrderByWithRelationInput;
    }): Promise<Business[]> {
        const { skip, take, cursor, where, orderBy } = params;
        return this.prisma.business.findMany({
            skip,
            take,
            cursor,
            where,
            orderBy,
        });
    }

    async findMyBusiness(ownerId: string): Promise<Business | null> {
        return this.prisma.business.findUnique({
            where: { ownerId },
            include: {
                events: true,
                categories: {
                    include: { items: true }
                }
            },
        });
    }

    async findOne(slug: string): Promise<Business | null> {
        const business = await this.prisma.business.findUnique({
            where: { slug },
            include: {
                events: true,
                categories: {
                    include: { items: true }
                }
            },
        });
        if (!business) throw new NotFoundException('Business not found');
        return business;
    }

    async update(id: string, data: Prisma.BusinessUpdateInput): Promise<Business> {
        return this.prisma.business.update({
            where: { id },
            data,
        });
    }

    async remove(id: string): Promise<Business> {
        return this.prisma.business.delete({
            where: { id },
        });
    }

    // --- CATEGORY API ---
    async createCategory(businessId: string, name: string) {
        return this.prisma.menuCategory.create({
            data: { name, businessId },
        });
    }

    async updateCategory(id: string, name: string) {
        return this.prisma.menuCategory.update({
            where: { id },
            data: { name },
        });
    }

    async deleteCategory(id: string) {
        return this.prisma.menuCategory.delete({
            where: { id },
        });
    }

    // --- MENU ITEM API ---
    async createMenuItem(categoryId: string, data: any) {
        return this.prisma.menuItem.create({
            data: {
                ...data,
                category: { connect: { id: categoryId } },
            },
        });
    }

    async updateMenuItem(id: string, data: any) {
        return this.prisma.menuItem.update({
            where: { id },
            data,
        });
    }

    async deleteMenuItem(id: string) {
        return this.prisma.menuItem.delete({
            where: { id },
        });
    }
}
