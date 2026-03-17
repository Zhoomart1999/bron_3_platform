import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma.service';
import { Event, Prisma } from '@prisma/client';

@Injectable()
export class EventService {
    constructor(private prisma: PrismaService) { }

    async create(data: Prisma.EventCreateInput): Promise<Event> {
        return this.prisma.event.create({
            data,
        });
    }

    async findAll(params: {
        skip?: number;
        take?: number;
        where?: Prisma.EventWhereInput;
        orderBy?: Prisma.EventOrderByWithRelationInput;
    }): Promise<Event[]> {
        return this.prisma.event.findMany(params);
    }

    async findOne(id: string): Promise<Event | null> {
        const event = await this.prisma.event.findUnique({
            where: { id },
            include: { business: true },
        });
        if (!event) throw new NotFoundException('Event not found');
        return event;
    }

    async update(id: string, data: Prisma.EventUpdateInput): Promise<Event> {
        return this.prisma.event.update({
            where: { id },
            data,
        });
    }

    async remove(id: string): Promise<Event> {
        return this.prisma.event.delete({
            where: { id },
        });
    }
}
