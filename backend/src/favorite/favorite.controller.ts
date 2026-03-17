import { Controller, Get, Post, Body, Param, Delete, UseGuards, Request } from '@nestjs/common';
import { FavoriteService } from './favorite.service';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';

@Controller('favorite')
export class FavoriteController {
  constructor(private readonly favoriteService: FavoriteService) { }

  @UseGuards(JwtAuthGuard)
  @Post()
  toggle(@Body() body: { businessId: string }, @Request() req) {
    return this.favoriteService.toggleFavorite(req.user.userId, body.businessId);
  }

  @UseGuards(JwtAuthGuard)
  @Get()
  findAll(@Request() req) {
    return this.favoriteService.findAll(req.user.userId);
  }

  @UseGuards(JwtAuthGuard)
  @Get('check/:businessId')
  checkStatus(@Param('businessId') businessId: string, @Request() req) {
    return this.favoriteService.checkStatus(req.user.userId, businessId);
  }
}
