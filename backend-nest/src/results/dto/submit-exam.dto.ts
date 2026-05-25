import { Type } from 'class-transformer';
import { IsArray, IsInt, IsOptional, Min, ValidateNested } from 'class-validator';

export class SubmitAnswerDto {
  @IsInt()
  @Min(1)
  question_id!: number;

  @IsOptional()
  @IsInt()
  @Min(1)
  selected_answer_id?: number | null;
}

export class SubmitExamDto {
  @IsInt()
  @Min(1)
  exam_id!: number;

  @IsInt()
  @Min(0)
  duration_seconds!: number;

  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => SubmitAnswerDto)
  answers!: SubmitAnswerDto[];
}
