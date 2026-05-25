import { ConflictException, Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcryptjs';
import { PrismaService } from '../prisma/prisma.service';
import { LoginDto } from './dto/login.dto';
import { RegisterDto } from './dto/register.dto';

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwt: JwtService,
  ) {}

  async register(dto: RegisterDto) {
    const email = dto.email.trim().toLowerCase();
    const existed = await this.prisma.user.findUnique({ where: { email } });
    if (existed) {
      throw new ConflictException('Email đã được sử dụng');
    }

    const password = await bcrypt.hash(dto.password, 12);
    const user = await this.prisma.user.create({
      data: {
        name: dto.name.trim(),
        email,
        password,
      },
      select: { id: true, name: true, email: true, avatar: true },
    });

    return {
      user,
      token: this.signToken(user.id, user.email),
    };
  }

  async login(dto: LoginDto) {
    const email = dto.email.trim().toLowerCase();
    const user = await this.prisma.user.findUnique({ where: { email } });
    if (!user || !(await bcrypt.compare(dto.password, user.password))) {
      throw new UnauthorizedException('Email hoặc mật khẩu không đúng');
    }

    return {
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        avatar: user.avatar,
      },
      token: this.signToken(user.id, user.email),
    };
  }

  async profile(userId: number) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, name: true, email: true, avatar: true, createdAt: true },
    });

    if (!user) {
      throw new UnauthorizedException('Tài khoản không còn tồn tại');
    }

    const stats = await this.prisma.result.aggregate({
      where: { userId },
      _count: { id: true },
      _avg: { score: true },
      _max: { score: true },
    });

    return {
      user: {
        ...user,
        created_at: user.createdAt,
      },
      stats: {
        total_exams: stats._count.id,
        avg_score: Number(stats._avg.score ?? 0),
        best_score: Number(stats._max.score ?? 0),
      },
    };
  }

  private signToken(userId: number, email: string) {
    return this.jwt.sign({ sub: userId, email });
  }
}
