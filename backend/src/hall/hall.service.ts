import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma.service';
import { Hall, Prisma } from '@prisma/client';

@Injectable()
export class HallService {
    constructor(private prisma: PrismaService) { }

    async create(data: Prisma.HallCreateInput): Promise<Hall> {
        return this.prisma.hall.create({
            data,
        });
    }

    async findAllByBusiness(businessId: string): Promise<Hall[]> {
        return this.prisma.hall.findMany({
            where: { businessId },
            include: { events: true },
        });
    }

    async findOne(id: string): Promise<Hall | null> {
        const hall = await this.prisma.hall.findUnique({
            where: { id },
            include: { events: true },
        });
        if (!hall) throw new NotFoundException('Hall not found');
        return hall;
    }

    async update(id: string, data: Prisma.HallUpdateInput): Promise<Hall> {
        return this.prisma.hall.update({
            where: { id },
            data,
        });
    }

    async remove(id: string): Promise<Hall> {
        return this.prisma.hall.delete({
            where: { id },
        });
    }

    async findOrCreateMainHall(businessId: string): Promise<Hall> {
        const halls = await this.findAllByBusiness(businessId);
        if (halls.length > 0) return halls[0];

        return this.create({
            name: 'Основной зал',
            business: { connect: { id: businessId } },
            layoutJson: {},
        });
    }
}
