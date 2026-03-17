import { Injectable, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../prisma.service';
import { Booking, Prisma } from '@prisma/client';
import { NotificationService } from '../notification/notification.service';

@Injectable()
export class BookingService {
    constructor(
        private prisma: PrismaService,
        private notificationService: NotificationService,
    ) { }

    async create(data: any): Promise<Booking> {
        // Build the where clause for conflict check
        const conflictWhere: any = {
            businessId: data.businessId,
            tableName: data.tableName,
            status: { in: ['PENDING', 'CONFIRMED', 'OCCUPIED'] },
        };

        if (data.eventId) {
            conflictWhere.eventId = data.eventId;
        } else {
            conflictWhere.date = data.date;
            conflictWhere.time = data.time;
        }

        const existing = await this.prisma.booking.findFirst({
            where: conflictWhere,
        });

        if (existing) {
            throw new BadRequestException('Это место уже забронировано на выбранный сеанс/время');
        }

        // Handle payment if provided
        let paymentId: string | null = null;
        if (data.paymentMethod) {
            // Mock payment processing
            const payment = await this.prisma.payment.create({
                data: {
                    amount: 500, // Default deposit
                    status: 'SUCCESS',
                    provider: data.paymentMethod,
                }
            });
            paymentId = payment.id;
        }

        const booking = await this.prisma.booking.create({
            data: {
                ...data,
                paymentMethod: data.paymentMethod,
                paymentId: paymentId,
                user: data.userId ? { connect: { id: data.userId } } : undefined,
                business: { connect: { id: data.businessId } },
                event: data.eventId ? { connect: { id: data.eventId } } : undefined,
                hall: data.hallId ? { connect: { id: data.hallId } } : undefined,
            }
        });

        // Notify business
        await this.notificationService.notifyBusiness(
            booking.businessId,
            'Новая Бронь',
            `Новая бронь (+оплата ${data.paymentMethod}): стол ${booking.tableName} на ${booking.guests} персон.`,
        );

        return booking;
    }

    async findAll(params: {
        where?: any;
        include?: any;
    }): Promise<Booking[]> {
        return this.prisma.booking.findMany(params);
    }

    async findMyBusinessBookings(ownerId: string): Promise<Booking[]> {
        const business = await this.prisma.business.findUnique({ where: { ownerId } });
        if (!business) return [];
        return this.prisma.booking.findMany({
            where: { businessId: business.id },
            include: { user: true },
        });
    }

    async updateStatus(id: string, status: any): Promise<Booking> {
        return this.prisma.booking.update({
            where: { id },
            data: { status },
        });
    }
}
