import { Body, Controller, Get, Post, Req, UseGuards } from '@nestjs/common';
import { Request } from 'express';
import { ok } from '../common/api-response';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { AuthUser } from '../auth/jwt.strategy';
import { SubmitExamDto } from './dto/submit-exam.dto';
import { ResultsService } from './results.service';

type RequestWithUser = Request & { user: AuthUser };

@UseGuards(JwtAuthGuard)
@Controller('results')
export class ResultsController {
  constructor(private readonly results: ResultsService) {}

  @Post('submit')
  async submit(@Req() req: RequestWithUser, @Body() dto: SubmitExamDto) {
    return ok(await this.results.submit(req.user.id, dto), 'Nộp bài thành công');
  }

  @Get('history')
  async history(@Req() req: RequestWithUser) {
    return ok(await this.results.history(req.user.id), 'Lịch sử thi');
  }

  @Get('analysis')
  async analysis(@Req() req: RequestWithUser) {
    return ok(await this.results.analysis(req.user.id), 'Phân tích kiến thức');
  }
}
