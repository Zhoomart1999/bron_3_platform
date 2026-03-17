import { Module } from '@nestjs/common';
import { HallService } from './hall.service';
import { HallController } from './hall.controller';
import { PrismaService } from '../prisma.service';
import { BusinessService } from '../business/business.service';

@Module({
    controllers: [HallController],
    providers: [HallService, PrismaService, BusinessService],
    exports: [HallService],
})
export class HallModule { }
