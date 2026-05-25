import { PrismaClient, Difficulty } from '@prisma/client';
import * as bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

type SeedQuestion = {
  topic: string;
  content: string;
  explanation: string;
  answers: Array<{ content: string; isCorrect: boolean }>;
};

async function main() {
  await prisma.$executeRawUnsafe(`
    TRUNCATE TABLE
      result_details,
      results,
      answers,
      questions,
      exams,
      subjects,
      users
    RESTART IDENTITY CASCADE
  `);

  const password = await bcrypt.hash('123456', 12);
  await prisma.user.createMany({
    data: [
      { name: 'Nguyễn Văn An', email: 'an@example.com', password },
      { name: 'Trần Thị Bình', email: 'binh@example.com', password },
    ],
  });

  const subjects = [
    await prisma.subject.create({ data: { name: 'Toán học', icon: 'calculate', color: '#1565C0', description: 'Đại số, Hình học, Giải tích' } }),
    await prisma.subject.create({ data: { name: 'Vật lý', icon: 'bolt', color: '#00838F', description: 'Cơ học, Điện học, Quang học' } }),
    await prisma.subject.create({ data: { name: 'Hóa học', icon: 'science', color: '#2E7D32', description: 'Hóa vô cơ, Hóa hữu cơ' } }),
    await prisma.subject.create({ data: { name: 'Tiếng Anh', icon: 'menu_book', color: '#6A1B9A', description: 'Ngữ pháp, Từ vựng, Đọc hiểu' } }),
  ];

  await createExam(subjects[0].id, 'Đề Toán - Hàm Số và Đạo Hàm', 'Kiểm tra kiến thức hàm số và đạo hàm cơ bản', Difficulty.medium, mathQuestions);
  await createExam(subjects[1].id, 'Đề Lý - Dao Động Cơ', 'Kiểm tra kiến thức dao động điều hòa và con lắc', Difficulty.medium, physicsQuestions);
  await createExam(subjects[2].id, 'Đề Hóa - Este và Lipit', 'Tính chất hóa học của este và chất béo', Difficulty.medium, chemistryQuestions);
  await createExam(subjects[3].id, 'Đề Anh - Ngữ Pháp Cơ Bản', 'Thì động từ, câu điều kiện, mệnh đề quan hệ', Difficulty.easy, englishQuestions);
}

async function createExam(subjectId: number, title: string, description: string, difficulty: Difficulty, questions: SeedQuestion[]) {
  await prisma.exam.create({
    data: {
      subjectId,
      title,
      description,
      durationMinutes: 30,
      totalQuestions: questions.length,
      difficulty,
      questions: {
        create: questions.map((question) => ({
          topic: question.topic,
          content: question.content,
          explanation: question.explanation,
          answers: {
            create: question.answers,
          },
        })),
      },
    },
  });
}

const mathQuestions: SeedQuestion[] = [
  {
    topic: 'Hàm số',
    content: 'Hàm số y = x^2 - 4x + 3 đạt giá trị nhỏ nhất tại x = ?',
    explanation: 'Hàm bậc hai có đỉnh tại x = -b / 2a = 2.',
    answers: correct('x = 2', ['x = 1', 'x = 3', 'x = 4']),
  },
  {
    topic: 'Đạo hàm',
    content: 'Đạo hàm của f(x) = 3x^3 - 2x^2 + x - 5 là:',
    explanation: "f'(x) = 9x^2 - 4x + 1.",
    answers: correct('9x^2 - 4x + 1', ['9x^2 + 4x + 1', '3x^2 - 4x + 1', '9x^2 - 4x - 1']),
  },
  {
    topic: 'Hàm số',
    content: 'Đồ thị hàm số y = 2x + 1 đi qua điểm nào?',
    explanation: 'Thay (1, 3) vào phương trình: 3 = 2*1 + 1.',
    answers: correct('(1, 3)', ['(0, 0)', '(2, 3)', '(-1, 1)']),
  },
  {
    topic: 'Phương trình',
    content: 'Phương trình x^2 - 5x + 6 = 0 có nghiệm là:',
    explanation: 'Phân tích thành (x - 2)(x - 3) = 0.',
    answers: correct('x = 2 và x = 3', ['x = 1 và x = 6', 'x = -2 và x = -3', 'x = 1 và x = 5']),
  },
  {
    topic: 'Đạo hàm',
    content: 'Đạo hàm của f(x) = sin(2x) là:',
    explanation: "Theo quy tắc hàm hợp: f'(x) = 2cos(2x).",
    answers: correct('2cos(2x)', ['cos(2x)', '-2cos(2x)', '-cos(2x)']),
  },
];

const physicsQuestions: SeedQuestion[] = [
  {
    topic: 'Dao động điều hòa',
    content: 'Một vật dao động điều hòa có chu kỳ T = 2s. Tần số là:',
    explanation: 'f = 1 / T = 0,5 Hz.',
    answers: correct('0,5 Hz', ['0,25 Hz', '1 Hz', '2 Hz']),
  },
  {
    topic: 'Con lắc đơn',
    content: 'Con lắc đơn dài 1m, lấy g = 10 m/s^2. Chu kỳ xấp xỉ là:',
    explanation: 'T = 2π√(l/g) xấp xỉ 2 giây.',
    answers: correct('2 giây', ['1 giây', '3 giây', 'π giây']),
  },
  {
    topic: 'Dao động điều hòa',
    content: 'Trong x = 4cos(2πt + π/3) cm, biên độ là:',
    explanation: 'Biên độ là hệ số trước cos: 4 cm.',
    answers: correct('4 cm', ['2 cm', '6 cm', '8 cm']),
  },
  {
    topic: 'Năng lượng dao động',
    content: 'Khi vật qua vị trí cân bằng trong dao động điều hòa thì:',
    explanation: 'Tại vị trí cân bằng, động năng cực đại và thế năng bằng 0.',
    answers: correct('Động năng cực đại, thế năng bằng 0', ['Vận tốc bằng 0', 'Thế năng cực đại', 'Cả động năng và thế năng cực đại']),
  },
  {
    topic: 'Con lắc lò xo',
    content: 'Con lắc lò xo có k = 100 N/m, m = 0,25 kg. Chu kỳ xấp xỉ là:',
    explanation: 'T = 2π√(m/k) xấp xỉ 0,314 s.',
    answers: correct('0,314 s', ['0,1 s', '0,5 s', '1 s']),
  },
];

const chemistryQuestions: SeedQuestion[] = [
  {
    topic: 'Este',
    content: 'Este là sản phẩm phản ứng giữa:',
    explanation: 'Este được tạo từ phản ứng giữa axit và ancol.',
    answers: correct('Axit và ancol', ['Axit và bazơ', 'Ancol và bazơ', 'Hai ancol']),
  },
  {
    topic: 'Este',
    content: 'Công thức chung của este no, đơn chức, mạch hở là:',
    explanation: 'Este no đơn chức mạch hở có dạng CnH2nO2.',
    answers: correct('CnH2nO2', ['CnH2n+2O2', 'CnH2n-2O2', 'CnH2nO']),
  },
  {
    topic: 'Phản ứng thủy phân',
    content: 'Thủy phân este trong môi trường kiềm gọi là:',
    explanation: 'Đó là phản ứng xà phòng hóa.',
    answers: correct('Phản ứng xà phòng hóa', ['Phản ứng este hóa', 'Phản ứng trung hòa', 'Phản ứng oxi hóa']),
  },
  {
    topic: 'Lipit',
    content: 'Chất béo là:',
    explanation: 'Chất béo là trieste của glycerol với axit béo.',
    answers: correct('Trieste của glycerol với axit béo', ['Muối của axit béo', 'Dieste của glycerol', 'Monoeste của glycerol']),
  },
  {
    topic: 'Lipit',
    content: 'Dầu thực vật khác mỡ động vật chủ yếu ở:',
    explanation: 'Dầu thực vật chứa nhiều axit béo không no hơn.',
    answers: correct('Mức độ no của axit béo', ['Trạng thái vật lý', 'Màu sắc', 'Khả năng tan trong nước']),
  },
];

const englishQuestions: SeedQuestion[] = [
  {
    topic: 'Thì hiện tại hoàn thành',
    content: 'She _____ in Hanoi for 5 years.',
    explanation: 'Dùng present perfect với “for”.',
    answers: correct('has lived', ['live', 'lives', 'lived']),
  },
  {
    topic: 'Câu điều kiện',
    content: 'If I _____ rich, I would travel the world.',
    explanation: 'Câu điều kiện loại 2 dùng were.',
    answers: correct('were', ['am', 'was', 'be']),
  },
  {
    topic: 'Mệnh đề quan hệ',
    content: 'The book _____ I bought yesterday is very interesting.',
    explanation: 'Dùng which/that thay thế tân ngữ chỉ vật.',
    answers: correct('which', ['who', 'whom', 'whose']),
  },
  {
    topic: 'Từ vựng',
    content: 'What is the synonym of “happy”?',
    explanation: 'Joyful đồng nghĩa với happy.',
    answers: correct('Joyful', ['Sad', 'Angry', 'Tired']),
  },
  {
    topic: 'Thì quá khứ đơn',
    content: 'They _____ to school by bus last week.',
    explanation: 'Last week dùng quá khứ đơn: went.',
    answers: correct('went', ['go', 'goes', 'going']),
  },
];

function correct(answer: string, wrongAnswers: string[]) {
  return [
    { content: answer, isCorrect: true },
    ...wrongAnswers.map((content) => ({ content, isCorrect: false })),
  ];
}

main()
  .then(async () => {
    await prisma.$disconnect();
  })
  .catch(async (error) => {
    console.error(error);
    await prisma.$disconnect();
    process.exit(1);
  });
