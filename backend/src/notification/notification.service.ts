import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../prisma.service';

@Injectable()
export class NotificationService {
    private readonly logger = new Logger(NotificationService.name);

    constructor(private prisma: PrismaService) { }

    async sendPushNotification(token: string, title: string, body: string, data?: any) {
        this.logger.log(`Sending notification to ${token}: ${title} - ${body}`);
        // In production, use firebase-admin:
        // admin.messaging().send({ token, notification: { title, body }, data });
    }

    async notifyBusiness(businessId: string, title: string, body: string) {
        this.logger.log(`Notifying business ${businessId}: ${title}`);

        // Find business owner
        const business = await this.prisma.business.findUnique({
            where: { id: businessId },
            select: { ownerId: true }
        });

        if (business) {
            await this.prisma.notification.create({
                data: {
                    userId: business.ownerId,
                    title,
                    message: body,
                }
            });
        }
    }

    async notifyUser(userId: string, title: string, body: string) {
        this.logger.log(`Notifying user ${userId}: ${title}`);
        await this.prisma.notification.create({
            data: {
                userId,
                title,
                message: body,
            }
        });
    }

    async getUserNotifications(userId: string) {
        return this.prisma.notification.findMany({
            where: { userId },
            orderBy: { createdAt: 'desc' }
        });
    }

    async markAsRead(userId: string, notificationId: string) {
        return this.prisma.notification.updateMany({
            where: { id: notificationId, userId },
            data: { isRead: true }
        });
    }

    async markAllAsRead(userId: string) {
        return this.prisma.notification.updateMany({
            where: { userId, isRead: false },
            data: { isRead: true }
        });
    }
}
