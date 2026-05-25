import { Controller, Get, Query } from '@nestjs/common';
import { ok } from '../common/api-response';
import { ListExamsDto } from './dto/list-exams.dto';
import { ListQuestionsDto } from './dto/list-questions.dto';
import { ExamsService } from './exams.service';

@Controller()
export class ExamsController {
  constructor(private readonly exams: ExamsService) {}

  @Get('exams')
  async index(@Query() query: ListExamsDto) {
    return ok(await this.exams.index(query.subject_id), 'Danh sách đề thi');
  }

  @Get('questions')
  async questions(@Query() query: ListQuestionsDto) {
    return ok(await this.exams.questions(query.exam_id), 'Danh sách câu hỏi');
  }
}
