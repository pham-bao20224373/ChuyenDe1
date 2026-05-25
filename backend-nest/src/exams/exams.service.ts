import { NotFoundException, Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class ExamsService {
  constructor(private readonly prisma: PrismaService) {}

  async index(subjectId?: number) {
    const exams = await this.prisma.exam.findMany({
      where: subjectId ? { subjectId } : undefined,
      orderBy: [{ subjectId: 'asc' }, { id: 'asc' }],
      include: {
        subject: {
          select: { name: true, color: true },
        },
        _count: {
          select: { questions: true },
        },
      },
    });

    return exams
      .filter((exam) => exam._count.questions > 0)
      .map((exam) => ({
        id: exam.id,
        subject_id: exam.subjectId,
        title: exam.title,
        description: exam.description,
        duration_minutes: exam.durationMinutes,
        total_questions: exam._count.questions,
        difficulty: exam.difficulty,
        subject_name: exam.subject.name,
        subject_color: exam.subject.color,
      }));
  }

  async questions(examId: number) {
    const exam = await this.prisma.exam.findUnique({
      where: { id: examId },
      include: {
        subject: { select: { name: true, color: true } },
        questions: {
          orderBy: { id: 'asc' },
          include: {
            answers: {
              select: { id: true, content: true },
            },
          },
        },
      },
    });

    if (!exam) {
      throw new NotFoundException('Không tìm thấy đề thi');
    }

    if (exam.questions.length === 0) {
      throw new NotFoundException('Đề thi không có câu hỏi');
    }

    return {
      exam: {
        id: exam.id,
        subject_id: exam.subjectId,
        title: exam.title,
        description: exam.description,
        duration_minutes: exam.durationMinutes,
        total_questions: exam.questions.length,
        difficulty: exam.difficulty,
        subject_name: exam.subject.name,
        subject_color: exam.subject.color,
      },
      questions: exam.questions.map((question) => ({
        id: question.id,
        topic: question.topic,
        content: question.content,
        answers: this.shuffle(question.answers),
      })),
    };
  }

  private shuffle<T>(items: T[]) {
    const result = [...items];
    for (let i = result.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [result[i], result[j]] = [result[j], result[i]];
    }
    return result;
  }
}
