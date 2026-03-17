import { Module } from '@nestjs/common';
import { PaymentService } from './payment.service';
import { PaymentController } from './payment.controller';
import { TicketModule } from '../ticket/ticket.module';
import { PrismaModule } from '../prisma/prisma.module';

@Module({
  imports: [TicketModule, PrismaModule],
  providers: [PaymentService],
  controllers: [PaymentController],
})
export class PaymentModule { }
