import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma.service';

@Injectable()
export class AnalyticsService {
    constructor(private prisma: PrismaService) { }

    async getBusinessAnalytics(businessId: string) {
        const [totalBookings, totalEvents, totalRevenue] = await Promise.all([
            this.prisma.booking.count({ where: { businessId } }),
            this.prisma.event.count({ where: { businessId } }),
            this.prisma.payment.aggregate({
                where: { ticket: { event: { businessId } } },
                _sum: { amount: true },
            }),
        ]);

        return {
            totalBookings,
            totalEvents,
            revenue: totalRevenue._sum.amount || 0,
        };
    }

    async getPlatformAnalytics() {
        const [totalUsers, totalBusinesses, totalPayments] = await Promise.all([
            this.prisma.user.count(),
            this.prisma.business.count(),
            this.prisma.payment.aggregate({
                _sum: { amount: true },
            }),
        ]);

        return {
            totalUsers,
            totalBusinesses,
            totalRevenue: totalPayments._sum.amount || 0,
        };
    }

    async getDashboardSummary(userId: string) {
        const business = await this.prisma.business.findUnique({
            where: { ownerId: userId },
            select: { id: true, rating: true }
        });

        if (!business) return null;

        const businessId = business.id;
        const now = new Date();
        const startOfDay = new Date(now.setHours(0, 0, 0, 0));
        const startOfMonth = new Date(now.getFullYear(), now.getMonth(), 1);

        const [todayBookings, monthlyRevenue, weeklyGuests] = await Promise.all([
            this.prisma.booking.count({
                where: { businessId, createdAt: { gte: startOfDay } }
            }),
            this.prisma.payment.aggregate({
                where: { createdAt: { gte: startOfMonth } }, // simplified for example
                _sum: { amount: true }
            }),
            this.prisma.booking.aggregate({
                where: { businessId, createdAt: { gte: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000) } },
                _sum: { guests: true }
            })
        ]);

        return {
            todayBookings,
            monthlyRevenue: monthlyRevenue._sum.amount || 0,
            weeklyGuests: weeklyGuests._sum.guests || 0,
            rating: business.rating,
        };
    }
}
