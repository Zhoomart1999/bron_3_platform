import { Module } from '@nestjs/common';
import { ServeStaticModule } from '@nestjs/serve-static';
import { join } from 'path';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { PrismaModule } from './prisma/prisma.module';
import { PrismaService } from './prisma.service';
import { AuthModule } from './auth/auth.module';
import { UserModule } from './user/user.module';
import { BusinessModule } from './business/business.module';
import { EventModule } from './event/event.module';
import { BookingModule } from './booking/booking.module';
import { PaymentModule } from './payment/payment.module';
import { NotificationModule } from './notification/notification.module';
import { AnalyticsModule } from './analytics/analytics.module';
import { FavoriteModule } from './favorite/favorite.module';
import { UploadModule } from './upload/upload.module';
import { StaffModule } from './staff/staff.module';
import { HallModule } from './hall/hall.module';

@Module({
  imports: [
    UserModule,
    AuthModule,
    BusinessModule,
    EventModule,
    BookingModule,
    PaymentModule,
    NotificationModule,
    AnalyticsModule,
    FavoriteModule,
    UploadModule,
    StaffModule,
    HallModule,
    ServeStaticModule.forRoot({
      rootPath: join(__dirname, '..', 'uploads'),
      serveRoot: '/uploads',
    }),
  ],
  controllers: [AppController],
  providers: [AppService, PrismaService],
})
export class AppModule { }
