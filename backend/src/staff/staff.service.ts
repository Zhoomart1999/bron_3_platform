import { Injectable, ConflictException, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma.service';
import { UserService } from '../user/user.service';
import { StaffRole, Prisma } from '@prisma/client';

@Injectable()
export class StaffService {
    constructor(
        private prisma: PrismaService,
        private userService: UserService,
    ) { }

    async createStaff(businessId: string, data: { name: string, email: string, password: string, role: StaffRole }) {
        // 1. Check if user already exists
        const existingUser = await this.userService.findOne(data.email);
        if (existingUser) {
            throw new ConflictException('User with this email already exists');
        }

        // 2. Create User
        const user = await this.userService.create({
            email: data.email,
            password: data.password,
            name: data.name,
            role: 'USER', // Staff members are technically USERS in the auth system
        });

        // 3. Create Staff record
        return this.prisma.staff.create({
            data: {
                userId: user.id,
                businessId: businessId,
                role: data.role,
            },
            include: {
                user: {
                    select: {
                        id: true,
                        email: true,
                        name: true,
                    }
                }
            }
        });
    }

    async findByBusiness(businessId: string) {
        return this.prisma.staff.findMany({
            where: { businessId },
            include: {
                user: {
                    select: {
                        id: true,
                        email: true,
                        name: true,
                    }
                }
            }
        });
    }

    async removeStaff(staffId: string) {
        const staff = await this.prisma.staff.findUnique({ where: { id: staffId } });
        if (!staff) throw new NotFoundException('Staff member not found');

        // Delete staff record (User remains in system as a guest user, or we could delete them too if needed)
        return this.prisma.staff.delete({ where: { id: staffId } });
    }

    async updateStaffRole(staffId: string, role: StaffRole) {
        return this.prisma.staff.update({
            where: { id: staffId },
            data: { role },
        });
    }
}
