import { Controller, Get } from '@nestjs/common';
import { ok } from '../common/api-response';
import { SubjectsService } from './subjects.service';

@Controller('subjects')
export class SubjectsController {
  constructor(private readonly subjects: SubjectsService) {}

  @Get()
  async index() {
    return ok(await this.subjects.index(), 'Danh sách môn học');
  }
}
