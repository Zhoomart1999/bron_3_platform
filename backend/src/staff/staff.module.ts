import { Module } from '@nestjs/common';
import { StaffService } from './staff.service';
import { StaffController } from './staff.controller';
import { PrismaService } from '../prisma.service';
import { UserService } from '../user/user.service';
import { BusinessService } from '../business/business.service';

@Module({
    providers: [StaffService, PrismaService, UserService, BusinessService],
    controllers: [StaffController],
    exports: [StaffService],
})
export class StaffModule { }
