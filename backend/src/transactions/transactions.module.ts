import { Module } from '@nestjs/common';
import { TransactionsController } from './transactions.controller.js';
import { TransactionsService } from './transactions.service.js';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard.js';

@Module({
  controllers: [TransactionsController],
  providers: [TransactionsService, JwtAuthGuard],
  exports: [TransactionsService],
})
export class TransactionsModule {}
