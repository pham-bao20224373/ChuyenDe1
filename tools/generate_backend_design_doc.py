from pathlib import Path

from docx import Document
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor


OUT = Path(r"C:\Users\My PC\Downloads\ThietKe_Backend_APP-CD2_NestJS_PostgreSQL.docx")


def shade_cell(cell, fill: str) -> None:
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:fill"), fill)
    tc_pr.append(shd)


def set_cell(cell, text: str, bold: bool = False) -> None:
    cell.text = ""
    p = cell.paragraphs[0]
    run = p.add_run(str(text))
    run.bold = bold
    if bold:
        run.font.color.rgb = RGBColor(255, 255, 255)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER


def table(doc: Document, headers: list[str], rows: list[list[str]]) -> None:
    t = doc.add_table(rows=1, cols=len(headers))
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.style = "Table Grid"
    for i, header in enumerate(headers):
        set_cell(t.rows[0].cells[i], header, True)
        shade_cell(t.rows[0].cells[i], "1F4E79")
    for row in rows:
        cells = t.add_row().cells
        for i, value in enumerate(row):
            set_cell(cells[i], value)
    doc.add_paragraph("")


def code(doc: Document, text: str) -> None:
    p = doc.add_paragraph()
    p.style = "No Spacing"
    run = p.add_run(text)
    run.font.name = "Consolas"
    run._element.rPr.rFonts.set(qn("w:eastAsia"), "Consolas")
    run.font.size = Pt(9)


def api_detail(
    doc: Document,
    title: str,
    method: str,
    endpoint: str,
    auth: str,
    purpose: str,
    request: str | None,
    response: str,
    tables: str,
) -> None:
    doc.add_heading(f"{method} {endpoint} - {title}", level=2)
    doc.add_paragraph(f"Mục đích: {purpose}")
    doc.add_paragraph(f"Yêu cầu xác thực: {auth}")
    if request:
        doc.add_heading("Input", level=3)
        code(doc, request)
    doc.add_heading("Output thành công", level=3)
    code(doc, response)
    doc.add_heading("Bảng liên quan", level=3)
    doc.add_paragraph(tables)


def main() -> None:
    doc = Document()
    sec = doc.sections[0]
    sec.top_margin = Inches(0.7)
    sec.bottom_margin = Inches(0.7)
    sec.left_margin = Inches(0.8)
    sec.right_margin = Inches(0.8)

    for style_name in ["Normal", "Heading 1", "Heading 2", "Heading 3"]:
        style = doc.styles[style_name]
        style.font.name = "Arial"
        style._element.rPr.rFonts.set(qn("w:eastAsia"), "Arial")
    doc.styles["Normal"].font.size = Pt(11)
    doc.styles["Heading 1"].font.size = Pt(16)
    doc.styles["Heading 1"].font.bold = True
    doc.styles["Heading 1"].font.color.rgb = RGBColor(31, 78, 121)
    doc.styles["Heading 2"].font.size = Pt(13)
    doc.styles["Heading 2"].font.bold = True
    doc.styles["Heading 2"].font.color.rgb = RGBColor(47, 84, 150)

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run("THIẾT KẾ BACKEND")
    r.bold = True
    r.font.size = Pt(24)
    r.font.color.rgb = RGBColor(31, 78, 121)

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run("Ứng dụng Luyện Thi Cấp 3 - App CD2")
    r.bold = True
    r.font.size = Pt(16)

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.add_run("Phiên bản hiện tại: Flutter + NestJS + PostgreSQL (pgAdmin 4)")

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run("Ngày cập nhật: 20/05/2026")
    r.italic = True

    doc.add_paragraph(
        "Tài liệu này viết lại thiết kế backend theo đúng dự án hiện tại: Flutter làm frontend, "
        "NestJS làm REST API, PostgreSQL lưu dữ liệu và pgAdmin 4 dùng để quản lý database. "
        "Thiết kế cũ dùng PHP/MySQL hoặc mô tả các chức năng chưa triển khai như Redis, refresh token, leaderboard nâng cao đã được loại bỏ khỏi bản này."
    )

    doc.add_page_break()

    doc.add_heading("1. Tổng quan hệ thống", level=1)
    doc.add_paragraph(
        "App CD2 là ứng dụng luyện thi cấp 3 cho các môn Toán học, Vật lý, Hóa học và Tiếng Anh. "
        "Backend cung cấp API dạng JSON cho Flutter. Người dùng đăng ký, đăng nhập, chọn môn, chọn đề, làm bài, nộp bài và xem lịch sử/phân tích kết quả."
    )
    table(
        doc,
        ["Thành phần", "Công nghệ hiện tại", "Vai trò"],
        [
            ["Frontend", "Flutter / Dart", "Giao diện app, quản lý trạng thái bằng Provider, gọi API"],
            ["Backend", "Node.js + NestJS 10", "REST API theo module Controller/Service"],
            ["Database", "PostgreSQL", "Lưu người dùng, môn học, đề thi, câu hỏi, đáp án, kết quả"],
            ["Quản lý DB", "pgAdmin 4", "Xem bảng, chạy SQL, thêm đề và câu hỏi"],
            ["ORM", "Prisma ORM", "Khai báo schema, migration, seed dữ liệu mẫu"],
            ["Auth", "JWT Bearer token", "Bảo vệ API profile, nộp bài, lịch sử, phân tích"],
            ["Mã hóa mật khẩu", "bcryptjs", "Hash password trước khi lưu"],
            ["Validation", "class-validator", "Kiểm tra request body/query"],
        ],
    )

    doc.add_heading("1.1 Cấu trúc thư mục", level=2)
    code(
        doc,
        """App_CD2/
├── lib/                         # Flutter frontend
│   ├── services/api_service.dart # Cấu hình base URL và gọi API
│   ├── providers/                # AuthProvider, ExamProvider
│   └── screens/                  # Login, Home, Exam, Result, History, Profile
├── backend-nest/                 # Backend NestJS hiện tại
│   ├── src/auth/                 # Đăng ký, đăng nhập, profile, JWT
│   ├── src/subjects/             # API môn học
│   ├── src/exams/                # API đề thi và câu hỏi
│   ├── src/results/              # API nộp bài, lịch sử, phân tích
│   ├── prisma/schema.prisma      # Cấu trúc database PostgreSQL
│   └── prisma/seed.ts            # Dữ liệu mẫu
└── database/
    └── add_4_exams_each_subject_pgadmin.sql # SQL thêm đề/câu hỏi bằng pgAdmin 4""",
    )

    doc.add_heading("2. Cấu hình chạy local", level=1)
    table(
        doc,
        ["Môi trường", "Base URL", "Ghi chú"],
        [
            ["Backend local", "http://localhost:3000/api", "NestJS chạy bằng npm run start:dev"],
            ["Android Emulator", "http://10.0.2.2:3000/api", "Flutter trên emulator gọi về máy host"],
            ["Chrome / Flutter Web", "http://localhost:3000/api", "Dùng khi chạy app bằng Chrome"],
            ["Điện thoại thật", "http://<IP-máy-tính>:3000/api", "Máy tính và điện thoại cùng Wi-Fi"],
        ],
    )
    doc.add_heading("2.1 File .env backend", level=2)
    code(
        doc,
        """DATABASE_URL="postgresql://postgres:123456@localhost:5432/app_cd2?schema=public"
JWT_SECRET="change_this_secret_before_deploy"
JWT_EXPIRES_IN="7d"
PORT=3000
CORS_ORIGIN="*\"""",
    )
    doc.add_paragraph(
        "Database hiện tên là app_cd2. Nếu mật khẩu PostgreSQL trong pgAdmin 4 khác 123456 thì cần sửa lại phần mật khẩu trong DATABASE_URL."
    )

    doc.add_heading("3. Quy ước response", level=1)
    table(
        doc,
        ["Trường", "Kiểu", "Mô tả"],
        [
            ["success", "boolean", "true nếu request thành công"],
            ["message", "string", "Thông báo ngắn gọn"],
            ["data", "object | array", "Dữ liệu trả về cho Flutter"],
        ],
    )
    code(
        doc,
        """{
  "success": true,
  "message": "Danh sách môn học",
  "data": [
    { "id": 1, "name": "Toán học", "exam_count": 5 }
  ]
}""",
    )
    table(
        doc,
        ["HTTP code", "Ý nghĩa", "Khi nào dùng"],
        [
            ["200", "OK", "Lấy dữ liệu thành công"],
            ["201", "Created", "Đăng ký thành công"],
            ["400", "Bad Request", "Sai dữ liệu đầu vào"],
            ["401", "Unauthorized", "Thiếu hoặc sai token"],
            ["404", "Not Found", "Không tìm thấy dữ liệu"],
            ["409", "Conflict", "Email đã tồn tại"],
            ["500", "Internal Server Error", "Lỗi server"],
        ],
    )

    doc.add_heading("4. Thiết kế cơ sở dữ liệu PostgreSQL", level=1)
    doc.add_paragraph(
        "Database được định nghĩa trong backend-nest/prisma/schema.prisma và có thể xem bằng pgAdmin 4. "
        "Các bảng dùng khóa chính kiểu Int tự tăng để dễ quản lý trong đồ án."
    )

    schemas = {
        "users": [
            ["id", "Int", "PK, auto increment", "ID người dùng"],
            ["name", "String", "NOT NULL", "Tên hiển thị"],
            ["email", "String", "UNIQUE", "Email đăng nhập"],
            ["password", "String", "NOT NULL", "Mật khẩu đã hash"],
            ["avatar", "String?", "NULL", "Ảnh đại diện"],
            ["created_at", "DateTime", "DEFAULT now()", "Ngày tạo"],
            ["updated_at", "DateTime", "auto update", "Ngày cập nhật"],
        ],
        "subjects": [
            ["id", "Int", "PK", "ID môn học"],
            ["name", "String", "NOT NULL", "Tên môn học"],
            ["icon", "String?", "NULL", "Icon hiển thị"],
            ["color", "String", "DEFAULT #2196F3", "Màu đại diện"],
            ["description", "String?", "NULL", "Mô tả môn"],
        ],
        "exams": [
            ["id", "Int", "PK", "ID đề thi"],
            ["subject_id", "Int", "FK subjects.id", "Đề thuộc môn nào"],
            ["title", "String", "NOT NULL", "Tên đề thi"],
            ["description", "String?", "NULL", "Mô tả đề"],
            ["duration_minutes", "Int", "DEFAULT 45", "Thời gian làm bài"],
            ["total_questions", "Int", "DEFAULT 0", "Số câu hỏi"],
            ["difficulty", "Enum", "easy | medium | hard", "Độ khó"],
        ],
        "questions": [
            ["id", "Int", "PK", "ID câu hỏi"],
            ["exam_id", "Int", "FK exams.id", "Thuộc đề nào"],
            ["topic", "String?", "NULL", "Chủ đề kiến thức"],
            ["content", "String", "NOT NULL", "Nội dung câu hỏi"],
            ["explanation", "String?", "NULL", "Giải thích đáp án"],
        ],
        "answers": [
            ["id", "Int", "PK", "ID đáp án"],
            ["question_id", "Int", "FK questions.id", "Thuộc câu hỏi nào"],
            ["content", "String", "NOT NULL", "Nội dung đáp án"],
            ["is_correct", "Boolean", "DEFAULT false", "Đáp án đúng hay sai"],
        ],
        "results": [
            ["id", "Int", "PK", "ID kết quả"],
            ["user_id", "Int", "FK users.id", "Người làm bài"],
            ["exam_id", "Int", "FK exams.id", "Đề đã làm"],
            ["score", "Decimal(5,2)", "DEFAULT 0", "Điểm thang 10"],
            ["total_questions", "Int", "DEFAULT 0", "Tổng số câu"],
            ["correct_answers", "Int", "DEFAULT 0", "Số câu đúng"],
            ["wrong_answers", "Int", "DEFAULT 0", "Số câu sai"],
            ["duration_seconds", "Int", "DEFAULT 0", "Thời gian làm bài"],
            ["submitted_at", "DateTime", "DEFAULT now()", "Thời điểm nộp"],
        ],
        "result_details": [
            ["id", "Int", "PK", "ID chi tiết"],
            ["result_id", "Int", "FK results.id", "Thuộc lần nộp bài nào"],
            ["question_id", "Int", "FK questions.id", "Câu hỏi đã trả lời"],
            ["selected_answer_id", "Int?", "FK answers.id", "Đáp án đã chọn"],
            ["is_correct", "Boolean", "DEFAULT false", "Câu này đúng hay sai"],
        ],
    }
    for name, rows in schemas.items():
        doc.add_heading(f"4.x Bảng {name}", level=2)
        table(doc, ["Cột", "Kiểu", "Ràng buộc", "Mô tả"], rows)

    doc.add_heading("4.8 Quan hệ dữ liệu", level=2)
    table(
        doc,
        ["Quan hệ", "Ý nghĩa"],
        [
            ["subjects 1 - n exams", "Một môn học có nhiều đề thi"],
            ["exams 1 - n questions", "Một đề thi có nhiều câu hỏi"],
            ["questions 1 - n answers", "Một câu hỏi có nhiều đáp án"],
            ["users 1 - n results", "Một người dùng có nhiều lần làm bài"],
            ["results 1 - n result_details", "Một lần nộp bài lưu chi tiết từng câu"],
        ],
    )

    doc.add_heading("5. Danh sách API hiện có", level=1)
    table(
        doc,
        ["Module", "Method", "Endpoint", "Xác thực", "Mục đích"],
        [
            ["Auth", "POST", "/api/auth/register", "Không", "Đăng ký"],
            ["Auth", "POST", "/api/auth/login", "Không", "Đăng nhập"],
            ["Auth", "GET", "/api/auth/profile", "Bearer token", "Hồ sơ user"],
            ["Subjects", "GET", "/api/subjects", "Không", "Danh sách môn học"],
            ["Exams", "GET", "/api/exams?subject_id=1", "Không", "Danh sách đề thi"],
            ["Exams", "GET", "/api/questions?exam_id=1", "Không", "Danh sách câu hỏi"],
            ["Results", "POST", "/api/results/submit", "Bearer token", "Nộp bài"],
            ["Results", "GET", "/api/results/history", "Bearer token", "Lịch sử thi"],
            ["Results", "GET", "/api/results/analysis", "Bearer token", "Phân tích kết quả"],
        ],
    )

    doc.add_heading("6. Chi tiết API", level=1)
    api_detail(
        doc,
        "Đăng ký tài khoản",
        "POST",
        "/api/auth/register",
        "Không",
        "Tạo tài khoản mới, hash mật khẩu và trả JWT token.",
        """{
  "name": "Nguyễn Văn A",
  "email": "a@example.com",
  "password": "123456"
}""",
        """{
  "success": true,
  "message": "Đăng ký thành công",
  "data": {
    "user": { "id": 1, "name": "Nguyễn Văn A", "email": "a@example.com" },
    "token": "jwt_token"
  }
}""",
        "users",
    )
    api_detail(
        doc,
        "Đăng nhập",
        "POST",
        "/api/auth/login",
        "Không",
        "Kiểm tra email/password và trả JWT token.",
        """{
  "email": "an@example.com",
  "password": "123456"
}""",
        """{
  "success": true,
  "message": "Đăng nhập thành công",
  "data": {
    "user": { "id": 1, "name": "Nguyễn Văn An", "email": "an@example.com" },
    "token": "jwt_token"
  }
}""",
        "users",
    )
    api_detail(
        doc,
        "Lấy hồ sơ",
        "GET",
        "/api/auth/profile",
        "Bearer token",
        "Lấy user hiện tại và thống kê tổng quan.",
        None,
        """{
  "success": true,
  "message": "Thông tin người dùng",
  "data": {
    "user": { "id": 1, "name": "Nguyễn Văn An", "email": "an@example.com" },
    "stats": { "total_exams": 2, "avg_score": 7.5, "best_score": 9 }
  }
}""",
        "users, results",
    )
    api_detail(
        doc,
        "Lấy danh sách môn học",
        "GET",
        "/api/subjects",
        "Không",
        "Trả danh sách môn và số lượng đề của từng môn.",
        None,
        """{
  "success": true,
  "message": "Danh sách môn học",
  "data": [
    { "id": 1, "name": "Toán học", "color": "#1565C0", "exam_count": 5 }
  ]
}""",
        "subjects, exams",
    )
    api_detail(
        doc,
        "Lấy danh sách đề",
        "GET",
        "/api/exams?subject_id=1",
        "Không",
        "Trả các đề thuộc môn đã chọn. Backend chỉ hiển thị đề có câu hỏi.",
        None,
        """{
  "success": true,
  "message": "Danh sách đề thi",
  "data": [
    { "id": 1, "title": "Đề Toán - Hàm Số", "total_questions": 5, "difficulty": "medium" }
  ]
}""",
        "exams, subjects, questions",
    )
    api_detail(
        doc,
        "Lấy câu hỏi theo đề",
        "GET",
        "/api/questions?exam_id=1",
        "Không",
        "Trả câu hỏi và đáp án đã xáo trộn. Không trả is_correct để tránh lộ đáp án.",
        None,
        """{
  "success": true,
  "message": "Danh sách câu hỏi",
  "data": {
    "exam": { "id": 1, "title": "Đề Toán - Hàm Số", "total_questions": 5 },
    "questions": [
      { "id": 1, "topic": "Hàm số", "content": "...", "answers": [ { "id": 1, "content": "x = 1" } ] }
    ]
  }
}""",
        "exams, questions, answers",
    )
    api_detail(
        doc,
        "Nộp bài",
        "POST",
        "/api/results/submit",
        "Bearer token",
        "Tính điểm, lưu kết quả và trả feedback. Backend lấy userId từ token, không nhận user_id từ client.",
        """{
  "exam_id": 1,
  "duration_seconds": 420,
  "answers": [
    { "question_id": 1, "selected_answer_id": 2 }
  ]
}""",
        """{
  "success": true,
  "message": "Nộp bài thành công",
  "data": {
    "result_id": 1,
    "score": 8,
    "correct_answers": 4,
    "wrong_answers": 1,
    "weak_topics": ["Đạo hàm"],
    "feedback": "Khá tốt! Cần ôn thêm: Đạo hàm."
  }
}""",
        "results, result_details, questions, answers",
    )
    api_detail(
        doc,
        "Lịch sử làm bài",
        "GET",
        "/api/results/history",
        "Bearer token",
        "Trả danh sách các lần làm bài của user hiện tại.",
        None,
        """{
  "success": true,
  "message": "Lịch sử thi",
  "data": [
    { "id": 1, "score": 8, "exam_title": "Đề Toán", "subject_name": "Toán học" }
  ]
}""",
        "results, exams, subjects",
    )
    api_detail(
        doc,
        "Phân tích kết quả",
        "GET",
        "/api/results/analysis",
        "Bearer token",
        "Group kết quả theo topic để xác định phần yếu/mạnh.",
        None,
        """{
  "success": true,
  "message": "Phân tích kiến thức",
  "data": {
    "overview": { "total_exams": 3, "avg_score": 7.5 },
    "weak_topics": ["Logarit"],
    "strong_topics": ["Hàm số"]
  }
}""",
        "results, result_details, questions",
    )

    doc.add_heading("7. Luồng nghiệp vụ chính", level=1)
    table(
        doc,
        ["Luồng", "Mô tả"],
        [
            ["Đăng nhập", "Flutter gọi /auth/login, nhận token và dùng token cho API riêng tư"],
            ["Xem môn", "HomeScreen gọi /subjects để lấy Toán, Lý, Hóa, Anh"],
            ["Chọn đề", "ExamListScreen gọi /exams?subject_id=..."],
            ["Làm bài", "ExamScreen gọi /questions?exam_id=..., đáp án đúng không bị trả về"],
            ["Nộp bài", "Flutter gửi danh sách câu trả lời, backend tính điểm và lưu results"],
            ["Lịch sử/phân tích", "User xem lại kết quả và topic yếu/mạnh"],
        ],
    )

    doc.add_heading("8. Quản lý dữ liệu bằng pgAdmin 4", level=1)
    doc.add_paragraph(
        "Bạn đang lưu database ở PostgreSQL và dùng pgAdmin 4 để quản lý. Khi thêm đề thủ công, cần thêm theo thứ tự: exams → questions → answers. "
        "Mỗi câu hỏi nên có đúng một đáp án is_correct = true."
    )
    table(
        doc,
        ["Bước", "Bảng", "Việc cần làm"],
        [
            ["1", "subjects", "Kiểm tra ID môn học cần thêm đề"],
            ["2", "exams", "Thêm đề thi với subject_id đúng"],
            ["3", "questions", "Thêm câu hỏi với exam_id đúng"],
            ["4", "answers", "Thêm 4 đáp án với question_id đúng, đánh dấu 1 đáp án đúng"],
        ],
    )
    doc.add_paragraph("File SQL đã tạo để thêm dữ liệu mẫu:")
    code(doc, r"C:\Users\My PC\AndroidStudioProjects\App_CD2\database\add_4_exams_each_subject_pgadmin.sql")

    doc.add_heading("9. Bảo mật và kiểm tra dữ liệu", level=1)
    table(
        doc,
        ["Hạng mục", "Cách xử lý hiện tại"],
        [
            ["Mật khẩu", "Hash bằng bcryptjs"],
            ["JWT", "API profile, submit, history, analysis yêu cầu Bearer token"],
            ["Không tin user_id client", "Backend lấy userId từ JWT"],
            ["Không lộ đáp án", "GET /questions không trả is_correct"],
            ["Chống nộp sai đề", "Submit kiểm tra question_id thuộc exam_id và answer_id thuộc question_id"],
            ["Transaction", "Lưu result và result_details bằng Prisma transaction"],
        ],
    )

    doc.add_heading("10. Phạm vi hiện tại và hướng mở rộng", level=1)
    table(
        doc,
        ["Chức năng", "Trạng thái", "Gợi ý"],
        [
            ["Refresh token", "Chưa triển khai", "Thêm khi cần đăng nhập lâu dài đa thiết bị"],
            ["Lưu token bền vững Flutter", "Chưa triển khai", "Dùng shared_preferences hoặc flutter_secure_storage"],
            ["Admin panel", "Chưa có", "Tạm dùng pgAdmin 4 hoặc Prisma Studio"],
            ["Leaderboard", "Chưa có", "Có thể thêm từ bảng results"],
            ["Deploy production", "Đang chạy local", "Deploy backend lên Render/Railway/VPS, DB lên Supabase/Neon/Railway"],
        ],
    )

    doc.add_heading("11. Lệnh chạy backend", level=1)
    code(
        doc,
        """cd backend-nest
npx prisma migrate dev --name init
npm run seed
npm run start:dev""",
    )
    doc.add_paragraph("Khi chạy thành công, terminal sẽ hiện: Nest application successfully started.")

    doc.add_heading("12. Tài khoản mẫu", level=1)
    table(
        doc,
        ["Email", "Mật khẩu"],
        [["an@example.com", "123456"], ["binh@example.com", "123456"]],
    )

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run("Tài liệu thiết kế backend App CD2 - NestJS + PostgreSQL + pgAdmin 4")
    r.italic = True
    r.font.size = Pt(9)

    if OUT.exists():
        OUT.unlink()
    doc.save(OUT)
    print(OUT)


if __name__ == "__main__":
    main()
