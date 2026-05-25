import { IsInt, Min } from 'class-validator';
import { Type } from 'class-transformer';

export class ListQuestionsDto {
  @Type(() => Number)
  @IsInt()
  @Min(1)
  exam_id!: number;
}
