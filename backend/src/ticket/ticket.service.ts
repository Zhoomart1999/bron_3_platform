import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../prisma.service';
import { Ticket, Prisma } from '@prisma/client';
import { v4 as uuidv4 } from 'uuid';

@Injectable()
export class TicketService {
    constructor(private prisma: PrismaService) { }

    async create(data: { userId: string; eventId: string; paymentId?: string }): Promise<Ticket> {
        const event = await this.prisma.event.findUnique({ where: { id: data.eventId } });
        if (!event) throw new NotFoundException('Event not found');
        if (event.quantity <= 0) throw new BadRequestException('No tickets left');

        // Decrement quantity and create ticket in a transaction
        const [ticket] = await this.prisma.$transaction([
            this.prisma.ticket.create({
                data: {
                    user: { connect: { id: data.userId } },
                    event: { connect: { id: data.eventId } },
                    qrCode: uuidv4(),
                    payment: data.paymentId ? { connect: { id: data.paymentId } } : undefined,
                },
            }),
            this.prisma.event.update({
                where: { id: data.eventId },
                data: { quantity: { decrement: 1 } },
            }),
        ]);

        return ticket;
    }

    async validate(qrCode: string): Promise<Ticket> {
        const ticket = await this.prisma.ticket.findUnique({
            where: { qrCode },
            include: { event: true, user: true },
        });
        if (!ticket) throw new NotFoundException('Invalid ticket');
        if (ticket.status !== 'ACTIVE') throw new BadRequestException('Ticket already used or cancelled');

        return this.prisma.ticket.update({
            where: { qrCode },
            data: { status: 'USED' },
        });
    }

    async findByUser(userId: string): Promise<Ticket[]> {
        return this.prisma.ticket.findMany({
            where: { userId },
            include: { event: { include: { business: true } } },
        });
    }
}
