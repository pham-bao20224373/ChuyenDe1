import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { SubmitExamDto } from './dto/submit-exam.dto';

@Injectable()
export class ResultsService {
  constructor(private readonly prisma: PrismaService) {}

  async submit(userId: number, dto: SubmitExamDto) {
    const exam = await this.prisma.exam.findUnique({
      where: { id: dto.exam_id },
      include: {
        questions: {
          include: {
            answers: true,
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

    const questionById = new Map(exam.questions.map((question) => [question.id, question]));
    const submittedQuestionIds = new Set(dto.answers.map((answer) => answer.question_id));

    if (submittedQuestionIds.size !== exam.questions.length) {
      throw new BadRequestException('Số lượng câu trả lời không khớp đề thi');
    }

    for (const questionId of submittedQuestionIds) {
      if (!questionById.has(questionId)) {
        throw new BadRequestException('Câu hỏi không thuộc đề thi này');
      }
    }

    const details = dto.answers.map((answer) => {
      const question = questionById.get(answer.question_id)!;
      const selected = answer.selected_answer_id
        ? question.answers.find((item) => item.id === answer.selected_answer_id)
        : null;

      if (answer.selected_answer_id && !selected) {
        throw new BadRequestException('Đáp án không thuộc câu hỏi đã chọn');
      }

      return {
        questionId: answer.question_id,
        selectedAnswerId: selected?.id ?? null,
        isCorrect: selected?.isCorrect ?? false,
      };
    });

    const correctCount = details.filter((detail) => detail.isCorrect).length;
    const totalQuestions = exam.questions.length;
    const wrongCount = totalQuestions - correctCount;
    const score = Number(((correctCount / totalQuestions) * 10).toFixed(2));

    const created = await this.prisma.$transaction(async (tx) => {
      const result = await tx.result.create({
        data: {
          userId,
          examId: exam.id,
          score: new Prisma.Decimal(score),
          totalQuestions,
          correctAnswers: correctCount,
          wrongAnswers: wrongCount,
          durationSeconds: dto.duration_seconds,
          details: {
            create: details,
          },
        },
      });

      return result;
    });

    const weakTopics = await this.weakTopicsForExam(userId, exam.id);

    return {
      result_id: created.id,
      score,
      total_questions: totalQuestions,
      correct_answers: correctCount,
      wrong_answers: wrongCount,
      duration_seconds: dto.duration_seconds,
      weak_topics: weakTopics,
      feedback: this.generateFeedback(score, weakTopics),
    };
  }

  async history(userId: number) {
    const results = await this.prisma.result.findMany({
      where: { userId },
      orderBy: { submittedAt: 'desc' },
      include: {
        exam: {
          include: {
            subject: true,
          },
        },
      },
    });

    return results.map((result) => ({
      id: result.id,
      score: Number(result.score),
      total_questions: result.totalQuestions,
      correct_answers: result.correctAnswers,
      wrong_answers: result.wrongAnswers,
      duration_seconds: result.durationSeconds,
      submitted_at: result.submittedAt,
      exam_title: result.exam.title,
      difficulty: result.exam.difficulty,
      subject_name: result.exam.subject.name,
      subject_color: result.exam.subject.color,
      subject_icon: result.exam.subject.icon,
    }));
  }

  async analysis(userId: number) {
    const rows = await this.prisma.$queryRaw<
      Array<{
        topic: string;
        total_attempts: bigint;
        correct_count: bigint;
        wrong_count: bigint;
        accuracy_percent: number;
      }>
    >`
      SELECT
        q.topic,
        COUNT(*) AS total_attempts,
        SUM(CASE WHEN rd.is_correct THEN 1 ELSE 0 END) AS correct_count,
        SUM(CASE WHEN rd.is_correct THEN 0 ELSE 1 END) AS wrong_count,
        ROUND((SUM(CASE WHEN rd.is_correct THEN 1 ELSE 0 END)::numeric / COUNT(*)) * 100, 1)::float AS accuracy_percent
      FROM result_details rd
      JOIN results r ON rd.result_id = r.id
      JOIN questions q ON rd.question_id = q.id
      WHERE r.user_id = ${userId} AND q.topic IS NOT NULL
      GROUP BY q.topic
      ORDER BY accuracy_percent ASC
    `;

    const overview = await this.prisma.result.aggregate({
      where: { userId },
      _count: { id: true },
      _avg: { score: true },
      _max: { score: true },
      _min: { score: true },
    });

    const topicStats = rows.map((row) => ({
      topic: row.topic,
      total_attempts: Number(row.total_attempts),
      correct_count: Number(row.correct_count),
      wrong_count: Number(row.wrong_count),
      accuracy_percent: row.accuracy_percent,
    }));
    const weakTopics = topicStats.filter((row) => row.accuracy_percent < 60).map((row) => row.topic);
    const strongTopics = topicStats.filter((row) => row.accuracy_percent >= 80).map((row) => row.topic);

    return {
      overview: {
        total_exams: overview._count.id,
        avg_score: Number(overview._avg.score ?? 0),
        best_score: Number(overview._max.score ?? 0),
        lowest_score: Number(overview._min.score ?? 0),
      },
      topic_stats: topicStats,
      weak_topics: weakTopics,
      strong_topics: strongTopics,
      message: weakTopics.length === 0
        ? 'Bạn đang học tốt! Tiếp tục duy trì nhé.'
        : `Bạn cần ôn luyện thêm: ${weakTopics.join(', ')}`,
    };
  }

  private async weakTopicsForExam(userId: number, examId: number) {
    const rows = await this.prisma.$queryRaw<Array<{ topic: string }>>`
      SELECT DISTINCT q.topic
      FROM result_details rd
      JOIN results r ON rd.result_id = r.id
      JOIN questions q ON rd.question_id = q.id
      WHERE r.user_id = ${userId}
        AND r.exam_id = ${examId}
        AND q.topic IS NOT NULL
        AND rd.is_correct = false
      ORDER BY q.topic ASC
    `;
    return rows.map((row) => row.topic);
  }

  private generateFeedback(score: number, weakTopics: string[]) {
    if (score >= 9) {
      return 'Xuất sắc! Bạn đã nắm rất vững kiến thức.';
    }
    if (score >= 7) {
      return weakTopics.length > 0
        ? `Khá tốt! Cần ôn thêm: ${weakTopics.join(', ')}.`
        : 'Khá tốt! Hãy tiếp tục luyện đề.';
    }
    if (score >= 5) {
      return weakTopics.length > 0
        ? `Cần cố gắng thêm. Hãy ôn kỹ hơn phần: ${weakTopics.join(', ')}.`
        : 'Cần cố gắng thêm. Hãy xem lại các câu đã làm sai.';
    }
    return weakTopics.length > 0
      ? `Điểm còn thấp. Bạn yếu ở phần: ${weakTopics.join(', ')}. Hãy xem lại lý thuyết.`
      : 'Điểm còn thấp. Hãy xem lại lý thuyết và làm lại đề.';
  }
}
