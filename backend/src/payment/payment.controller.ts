import {
    Controller,
    Post,
    Body,
    UseGuards,
    Request,
} from '@nestjs/common';
import { PaymentService } from './payment.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';

@Controller('payments')
export class PaymentController {
    constructor(private readonly paymentService: PaymentService) { }

    @Post('process')
    @UseGuards(JwtAuthGuard)
    process(@Body() body: any, @Request() req) {
        return this.paymentService.processPayment({
            ...body,
            userId: req.user.userId,
        });
    }
}
