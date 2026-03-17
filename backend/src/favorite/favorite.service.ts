import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma.service';

@Injectable()
export class FavoriteService {
  constructor(private prisma: PrismaService) { }

  async toggleFavorite(userId: string, businessId: string) {
    const existing = await this.prisma.favorite.findUnique({
      where: {
        userId_businessId: {
          userId,
          businessId,
        },
      },
    });

    if (existing) {
      await this.prisma.favorite.delete({
        where: { id: existing.id },
      });
      return { status: 'removed' };
    }

    const business = await this.prisma.business.findUnique({ where: { id: businessId } });
    if (!business) {
      throw new NotFoundException('Business not found');
    }

    const favorite = await this.prisma.favorite.create({
      data: {
        userId,
        businessId,
      },
    });

    return { status: 'added', favorite };
  }

  findAll(userId: string) {
    return this.prisma.favorite.findMany({
      where: { userId },
      include: {
        business: {
          select: {
            id: true,
            name: true,
            slug: true,
            image: true,
            category: true,
            rating: true,
            city: true,
          }
        }
      },
      orderBy: { createdAt: 'desc' }
    });
  }

  async checkStatus(userId: string, businessId: string) {
    const existing = await this.prisma.favorite.findUnique({
      where: {
        userId_businessId: {
          userId,
          businessId,
        },
      },
    });

    return { isFavorited: !!existing };
  }
}
