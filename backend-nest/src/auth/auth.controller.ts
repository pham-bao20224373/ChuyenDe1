import { Body, Controller, Get, Post, Req, UseGuards } from '@nestjs/common';
import { Request } from 'express';
import { ok } from '../common/api-response';
import { AuthService } from './auth.service';
import { LoginDto } from './dto/login.dto';
import { RegisterDto } from './dto/register.dto';
import { JwtAuthGuard } from './jwt-auth.guard';
import { AuthUser } from './jwt.strategy';

type RequestWithUser = Request & { user: AuthUser };

@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Post('register')
  async register(@Body() dto: RegisterDto) {
    return ok(await this.auth.register(dto), 'Đăng ký thành công');
  }

  @Post('login')
  async login(@Body() dto: LoginDto) {
    return ok(await this.auth.login(dto), 'Đăng nhập thành công');
  }

  @UseGuards(JwtAuthGuard)
  @Get('profile')
  async profile(@Req() req: RequestWithUser) {
    return ok(await this.auth.profile(req.user.id), 'Thông tin người dùng');
  }
}
