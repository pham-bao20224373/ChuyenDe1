# Hướng dẫn chạy App CD2 với NestJS + PostgreSQL

Tài liệu này dùng cho phiên bản backend mới trong thư mục `backend-nest`. Flutter vẫn nằm ở thư mục gốc dự án và gọi API NestJS qua `lib/services/api_service.dart`.

## 1. Kiến trúc mới

```text
App_CD2/
├── backend-nest/             # Backend NestJS + Prisma + PostgreSQL
│   ├── src/
│   │   ├── auth/             # Đăng ký, đăng nhập, profile, JWT
│   │   ├── subjects/         # Danh sách môn học
│   │   ├── exams/            # Danh sách đề và câu hỏi
│   │   ├── results/          # Nộp bài, lịch sử, phân tích
│   │   └── prisma/           # PrismaService
│   ├── prisma/
│   │   ├── schema.prisma     # Cấu trúc database PostgreSQL
│   │   └── seed.ts           # Dữ liệu mẫu
│   └── .env.example
├── lib/                      # Flutter frontend
└── database/                 # SQL cũ của backend PHP
```

Backend PHP cũ vẫn còn trong `backend/` để tham khảo, nhưng app Flutter hiện đã được chỉnh để gọi backend NestJS.

## 2. Vì sao chọn NestJS + PostgreSQL

NestJS phù hợp hơn PHP thuần vì có cấu trúc module rõ ràng, validation chuẩn, middleware/guard cho JWT, dễ test và dễ mở rộng. PostgreSQL phù hợp dữ liệu luyện thi vì users, môn học, đề thi, câu hỏi, đáp án, kết quả đều là dữ liệu quan hệ.

Điểm cải thiện so với backend PHP cũ:

- API riêng tư dùng JWT, không tin `user_id` client gửi lên.
- Nộp bài kiểm tra câu hỏi và đáp án có thuộc đúng đề không.
- Lưu kết quả bằng transaction.
- Database có schema/migration rõ ràng qua Prisma.
- Seed dữ liệu mẫu chạy lại được.

## 3. Cài PostgreSQL

Cách dễ nhất là dùng PostgreSQL local hoặc Docker.

### Dùng Docker

```bash
cd backend-nest
docker compose up -d
```

### Dùng PostgreSQL cài trực tiếp

Tạo database tên `app_cd2`, user/password tùy bạn. Sau đó sửa `DATABASE_URL` trong file `.env`.

## 4. Cài backend NestJS

```bash
cd backend-nest
copy .env.example .env
npm install
npx prisma generate
npx prisma migrate dev --name init
npm run seed
npm run start:dev
```

Nếu dùng macOS/Linux, thay `copy .env.example .env` bằng:

```bash
cp .env.example .env
```

Backend mặc định chạy tại:

```text
http://localhost:3000/api
```

Với Android Emulator, Flutter dùng:

```text
http://10.0.2.2:3000/api
```

## 5. Cấu hình Flutter gọi backend

File đã chỉnh:

```text
lib/services/api_service.dart
```

Mặc định:

```dart
http://10.0.2.2:3000/api
```

Nếu chạy trên điện thoại thật, lấy IP máy tính trong cùng mạng Wi-Fi rồi chạy:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.x.x:3000/api
```

Nếu chạy iOS Simulator:

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:3000/api
```

## 6. Tài khoản mẫu

Sau khi chạy `npm run seed`:

| Email | Mật khẩu |
|---|---|
| an@example.com | 123456 |
| binh@example.com | 123456 |

## 7. API chính

Base URL:

```text
http://localhost:3000/api
```

Public API:

| Method | Endpoint | Mô tả |
|---|---|---|
| POST | `/auth/register` | Đăng ký |
| POST | `/auth/login` | Đăng nhập |
| GET | `/subjects` | Danh sách môn |
| GET | `/exams?subject_id=1` | Danh sách đề |
| GET | `/questions?exam_id=1` | Câu hỏi và đáp án đã xáo trộn |

API cần token:

| Method | Endpoint | Mô tả |
|---|---|---|
| GET | `/auth/profile` | Hồ sơ user hiện tại |
| POST | `/results/submit` | Nộp bài |
| GET | `/results/history` | Lịch sử làm bài |
| GET | `/results/analysis` | Phân tích topic mạnh/yếu |

Ví dụ đăng nhập:

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"an@example.com\",\"password\":\"123456\"}"
```

Ví dụ gọi API cần token:

```bash
curl http://localhost:3000/api/auth/profile \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## 8. Luồng nộp bài

Flutter gửi:

```json
{
  "exam_id": 1,
  "duration_seconds": 420,
  "answers": [
    { "question_id": 1, "selected_answer_id": 2 },
    { "question_id": 2, "selected_answer_id": 5 }
  ]
}
```

Backend tự lấy `userId` từ JWT. Không gửi `user_id` từ Flutter nữa.

## 9. Lỗi thường gặp

### Flutter không kết nối được API

Kiểm tra:

- Backend NestJS đang chạy chưa.
- Android Emulator dùng `10.0.2.2`, không dùng `localhost`.
- Điện thoại thật phải dùng IP LAN của máy tính.
- Windows Firewall có chặn port `3000` không.

### Prisma không migrate được

Kiểm tra `DATABASE_URL` trong `backend-nest/.env`:

```text
postgresql://postgres:postgres@localhost:5432/app_cd2?schema=public
```

### Đăng nhập được nhưng profile/history lỗi 401

Token chưa được set hoặc request thiếu header:

```text
Authorization: Bearer <token>
```

Trong Flutter, token được set sau login/register qua `ApiService.setToken(token)`.

## 10. Gợi ý bước nâng cấp tiếp theo

- Lưu token bằng `shared_preferences` hoặc `flutter_secure_storage` để mở app lại vẫn đăng nhập.
- Thêm màn quản trị để CRUD môn học, đề thi, câu hỏi.
- Thêm migration/seed cho nhiều đề hơn.
- Deploy PostgreSQL lên Supabase/Neon/Railway và backend lên Render/Railway/VPS.
