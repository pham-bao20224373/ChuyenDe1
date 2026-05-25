import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class SubjectsService {
  constructor(private readonly prisma: PrismaService) {}

  async index() {
    const subjects = await this.prisma.subject.findMany({
      orderBy: { id: 'asc' },
      include: {
        _count: {
          select: { exams: true },
        },
      },
    });

    return subjects.map((subject) => ({
      id: subject.id,
      name: subject.name,
      icon: subject.icon,
      color: subject.color,
      description: subject.description,
      exam_count: subject._count.exams,
    }));
  }
}
