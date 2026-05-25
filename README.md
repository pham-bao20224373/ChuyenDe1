# App CD2 - Luyện Thi Cấp 3

Ứng dụng Flutter luyện thi Toán, Lý, Hóa, Anh. Backend mới dùng NestJS, Prisma và PostgreSQL.

## Cấu trúc chính

```text
lib/                         # Flutter app
backend-nest/                # NestJS + PostgreSQL backend mới
backend/                     # Backend PHP cũ, giữ lại để tham khảo
database/                    # SQL cũ
HUONG_DAN_NESTJS_POSTGRESQL.md
```

## Chạy nhanh backend mới

```bash
cd backend-nest
copy .env.example .env
npm install
npx prisma generate
npx prisma migrate dev --name init
npm run seed
npm run start:dev
```

API chạy tại:

```text
http://localhost:3000/api
```

Flutter mặc định gọi Android Emulator qua:

```text
http://10.0.2.2:3000/api
```

Xem hướng dẫn đầy đủ trong `HUONG_DAN_NESTJS_POSTGRESQL.md`.
