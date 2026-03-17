import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma.service';
import { Payment, Prisma } from '@prisma/client';
import { TicketService } from '../ticket/ticket.service';
import { NotificationService } from '../notification/notification.service';

@Injectable()
export class PaymentService {
    constructor(
        private prisma: PrismaService,
        private ticketService: TicketService,
        private notificationService: NotificationService,
    ) { }

    async processPayment(data: {
        userId: string;
        eventId: string;
        amount: number;
        provider: string;
    }): Promise<Payment> {
        // Simulate payment gateway logic here
        const status = 'SUCCESS';

        const payment = await this.prisma.payment.create({
            data: {
                amount: data.amount,
                status,
                provider: data.provider,
            },
        });

        if (status === 'SUCCESS') {
            await this.ticketService.create({
                userId: data.userId,
                eventId: data.eventId,
                paymentId: payment.id,
            });

            await this.notificationService.notifyUser(
                data.userId,
                'Ticket Purchased',
                'Your ticket is ready in your account.',
            );
        }

        return payment;
    }

    async findAll(): Promise<Payment[]> {
        return this.prisma.payment.findMany({
            orderBy: { createdAt: 'desc' },
        });
    }
}
