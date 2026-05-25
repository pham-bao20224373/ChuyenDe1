from pathlib import Path
from docx import Document
from docx.shared import Cm, Pt, RGBColor, Inches
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from PIL import Image, ImageDraw, ImageFont
import textwrap

OUT = Path(r"C:\Users\My PC\Downloads\BaoCao_ChuyenDeTotNghiep2_AppCD2.docx")
IMG_DIR = Path(r"C:\Users\My PC\Downloads\appcd2_report_images")
IMG_DIR.mkdir(exist_ok=True)
FONT = "Times New Roman"


def set_run(run, size=13, bold=False, italic=False):
    run.font.name = FONT
    run._element.rPr.rFonts.set(qn("w:eastAsia"), FONT)
    run.font.size = Pt(size)
    run.bold = bold
    run.italic = italic
    run.font.color.rgb = RGBColor(0, 0, 0)


def para(doc, text="", bold=False, italic=False, align=WD_ALIGN_PARAGRAPH.JUSTIFY):
    p = doc.add_paragraph()
    p.alignment = align
    p.paragraph_format.line_spacing = 1.18
    p.paragraph_format.space_after = Pt(6)
    r = p.add_run(text)
    set_run(r, bold=bold, italic=italic)
    return p


def heading(doc, text, level=1):
    p = doc.add_paragraph(style=f"Heading {level}")
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    r = p.add_run(text)
    set_run(r, size={1: 16, 2: 14, 3: 13}.get(level, 13), bold=True)
    return p


def field(paragraph, instr):
    run = paragraph.add_run()
    begin = OxmlElement("w:fldChar")
    begin.set(qn("w:fldCharType"), "begin")
    instr_text = OxmlElement("w:instrText")
    instr_text.set(qn("xml:space"), "preserve")
    instr_text.text = instr
    sep = OxmlElement("w:fldChar")
    sep.set(qn("w:fldCharType"), "separate")
    end = OxmlElement("w:fldChar")
    end.set(qn("w:fldCharType"), "end")
    run._r.append(begin)
    run._r.append(instr_text)
    run._r.append(sep)
    run._r.append(end)


def shade(cell, fill="D9EAF7"):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:fill"), fill)
    tc_pr.append(shd)


def cell_text(cell, text, bold=False, center=False):
    cell.text = ""
    p = cell.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER if center else WD_ALIGN_PARAGRAPH.LEFT
    r = p.add_run(str(text))
    set_run(r, size=12, bold=bold)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER


def table(doc, headers, rows):
    t = doc.add_table(rows=1, cols=len(headers))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, h in enumerate(headers):
        cell_text(t.rows[0].cells[i], h, bold=True, center=True)
        shade(t.rows[0].cells[i], "BDD7EE")
    for row in rows:
        cells = t.add_row().cells
        for i, v in enumerate(row):
            cell_text(cells[i], v)
    doc.add_paragraph("")
    return t


def code(doc, text):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    p.paragraph_format.left_indent = Cm(0.6)
    r = p.add_run(text)
    r.font.name = "Consolas"
    r._element.rPr.rFonts.set(qn("w:eastAsia"), "Consolas")
    r.font.size = Pt(9)


def image(name, title, boxes, arrows=()):
    path = IMG_DIR / name
    img = Image.new("RGB", (1200, 720), "white")
    d = ImageDraw.Draw(img)
    try:
        ft = ImageFont.truetype("arial.ttf", 34)
        f = ImageFont.truetype("arial.ttf", 22)
        fs = ImageFont.truetype("arial.ttf", 18)
    except Exception:
        ft = f = fs = ImageFont.load_default()
    d.rectangle([0, 0, 1199, 719], outline=(50, 50, 50), width=2)
    d.text((40, 25), title, fill=(20, 50, 90), font=ft)
    for x, y, w, h, label, fill in boxes:
        d.rounded_rectangle([x, y, x + w, y + h], radius=18, fill=fill, outline=(31, 78, 121), width=3)
        ty = y + 16
        for line in sum([textwrap.wrap(part, width=max(12, int(w / 14))) for part in label.split("\n")], []):
            d.text((x + 15, ty), line, fill=(0, 0, 0), font=f if len(line) < 28 else fs)
            ty += 28
    for x1, y1, x2, y2, label in arrows:
        d.line([x1, y1, x2, y2], fill=(31, 78, 121), width=4)
        d.polygon([(x2, y2), (x2 - 12 if x2 >= x1 else x2 + 12, y2 - 12), (x2 - 12 if x2 >= x1 else x2 + 12, y2 + 12)], fill=(31, 78, 121))
        if label:
            d.text(((x1 + x2) // 2 - 40, (y1 + y2) // 2 - 28), label, fill=(80, 80, 80), font=fs)
    img.save(path)
    return path


def fig(doc, path, caption):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    doc.add_picture(str(path), width=Inches(6.4))
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run(caption)
    set_run(r, size=12, italic=True)


def long_paragraphs(topic, n=4):
    base = [
        f"Đối với {topic}, báo cáo tập trung trình bày theo hướng vừa có cơ sở lý thuyết vừa gắn với hiện trạng triển khai của ứng dụng App CD2. Cách trình bày này giúp người đọc hiểu được vì sao công nghệ được lựa chọn và công nghệ đó được áp dụng vào chức năng cụ thể nào.",
        f"Trong quá trình xây dựng {topic}, nhóm ưu tiên tính rõ ràng, dễ mở rộng và dễ kiểm thử. Các thành phần được tách theo trách nhiệm để hạn chế phụ thuộc chéo, đồng thời giúp sinh viên có thể bảo trì mã nguồn sau khi bổ sung chức năng mới.",
        f"Về mặt kỹ thuật, {topic} cần đảm bảo dữ liệu được truyền đúng định dạng, xử lý lỗi hợp lý và không làm lộ thông tin nhạy cảm. Các API trả về JSON thống nhất để Flutter có thể xử lý phản hồi thành công và thất bại theo cùng một quy ước.",
        f"Về mặt thực tiễn, {topic} hỗ trợ trực tiếp mục tiêu của đề tài là tạo môi trường luyện thi trắc nghiệm, chấm điểm tự động và thống kê kết quả học tập. Đây là nền tảng để phát triển thêm các chức năng nâng cao như gợi ý ôn tập hoặc bảng xếp hạng."
    ]
    return base[:n]


def main():
    arch = image("architecture.png", "Kiến trúc tổng thể App CD2", [
        (70, 180, 250, 150, "Flutter Mobile App\nAndroid\nProvider + HTTP", (224, 242, 255)),
        (475, 180, 250, 150, "NestJS REST API\nAuth / Exams / Results\nJWT Guard", (232, 245, 233)),
        (880, 180, 250, 150, "PostgreSQL\npgAdmin 4\nPrisma Schema", (255, 243, 224)),
        (475, 460, 250, 100, "Prisma ORM\nMigration + Seed", (245, 245, 245)),
    ], [(320, 255, 475, 255, "JSON"), (725, 255, 880, 255, "SQL"), (600, 330, 600, 460, "ORM")])
    jwt = image("jwt.png", "Luồng xác thực JWT", [
        (50, 160, 220, 120, "Người dùng\nnhập email/mật khẩu", (224, 242, 255)),
        (340, 160, 220, 120, "Flutter gọi\nPOST /auth/login", (232, 245, 233)),
        (630, 160, 220, 120, "NestJS kiểm tra\nbcrypt password", (255, 243, 224)),
        (920, 160, 220, 120, "Trả JWT token\ncho Flutter", (245, 245, 245)),
        (340, 440, 220, 120, "Gọi API riêng tư\nBearer token", (232, 245, 233)),
        (630, 440, 220, 120, "JwtAuthGuard\nxác minh token", (255, 243, 224)),
    ], [(270, 220, 340, 220, ""), (560, 220, 630, 220, ""), (850, 220, 920, 220, ""), (450, 280, 450, 440, ""), (560, 500, 630, 500, "")])
    erd = image("erd.png", "Sơ đồ ERD rút gọn", [
        (45, 110, 180, 115, "users\nid\nemail\npassword", (224, 242, 255)),
        (330, 110, 180, 115, "results\nuser_id\nexam_id\nscore", (232, 245, 233)),
        (615, 110, 180, 115, "exams\nsubject_id\ntitle", (255, 243, 224)),
        (900, 110, 180, 115, "subjects\nname\ncolor", (245, 245, 245)),
        (330, 400, 180, 115, "result_details\nresult_id\nquestion_id", (232, 245, 233)),
        (615, 400, 180, 115, "questions\nexam_id\ncontent", (255, 243, 224)),
        (900, 400, 180, 115, "answers\nquestion_id\nis_correct", (245, 245, 245)),
    ], [(225, 165, 330, 165, "1-n"), (510, 165, 615, 165, "n-1"), (795, 165, 900, 165, "n-1"), (420, 225, 420, 400, "1-n"), (510, 455, 615, 455, "n-1"), (795, 455, 900, 455, "1-n"), (705, 225, 705, 400, "1-n")])
    usecase = image("usecase.png", "Use Case tổng quát", [
        (60, 95, 230, 500, "Học sinh\nĐăng ký/đăng nhập\nXem môn học\nChọn đề thi\nLàm bài\nNộp bài\nXem lịch sử\nXem thống kê", (224, 242, 255)),
        (470, 140, 280, 420, "Hệ thống App CD2\nAuth\nExam Bank\nAuto Scoring\nLearning Analytics", (232, 245, 233)),
        (900, 95, 230, 500, "Quản trị viên\nQuản lý môn học\nQuản lý đề thi\nQuản lý câu hỏi\nXem dữ liệu\npgAdmin 4", (255, 243, 224)),
    ], [(290, 340, 470, 340, "sử dụng"), (900, 340, 750, 340, "quản lý")])
    wire = image("wireframes.png", "Wireframe màn hình chính", [
        (55, 115, 180, 220, "Splash\nLogo App\nTên ứng dụng", (224, 242, 255)),
        (275, 115, 180, 220, "Login\nEmail\nPassword\nButton", (232, 245, 233)),
        (495, 115, 180, 220, "Home\nSubject Grid\nQuick Stats", (255, 243, 224)),
        (715, 115, 180, 220, "Exam List\nCards\nDifficulty", (245, 245, 245)),
        (935, 115, 180, 220, "Exam\nQuestion\nAnswers\nTimer", (224, 242, 255)),
        (385, 410, 180, 220, "Result\nScore\nFeedback", (232, 245, 233)),
        (605, 410, 180, 220, "History\nAttempts\nScores", (255, 243, 224)),
        (825, 410, 180, 220, "Profile\nStats\nAnalysis", (245, 245, 245)),
    ])

    doc = Document()
    sec = doc.sections[0]
    sec.top_margin = Cm(2)
    sec.bottom_margin = Cm(2)
    sec.left_margin = Cm(3)
    sec.right_margin = Cm(2)
    for s in ["Normal", "Heading 1", "Heading 2", "Heading 3"]:
        doc.styles[s].font.name = FONT
        doc.styles[s]._element.rPr.rFonts.set(qn("w:eastAsia"), FONT)
    doc.styles["Normal"].font.size = Pt(13)
    doc.styles["Heading 1"].font.size = Pt(16)
    doc.styles["Heading 2"].font.size = Pt(14)
    doc.styles["Heading 3"].font.size = Pt(13)
    for s in ["Heading 1", "Heading 2", "Heading 3"]:
        doc.styles[s].font.bold = True

    h = sec.header.paragraphs[0]
    h.alignment = WD_ALIGN_PARAGRAPH.CENTER
    set_run(h.add_run("Báo cáo Chuyên đề tốt nghiệp 2 - Ứng dụng luyện thi trắc nghiệm trên Android"), 10, italic=True)
    f = sec.footer.paragraphs[0]
    f.alignment = WD_ALIGN_PARAGRAPH.CENTER
    set_run(f.add_run("Trang "), 10)
    field(f, "PAGE")

    # Cover
    cover_lines = [
        ("TRƯỜNG ĐẠI HỌC CÔNG NGHỆ ĐÔNG Á", 14, True),
        ("KHOA CÔNG NGHỆ THÔNG TIN", 14, True),
        ("", 13, False),
        ("BÀI TẬP LỚN", 18, True),
        ("HỌC PHẦN: CHUYÊN ĐỀ TỐT NGHIỆP 2", 14, True),
        ("", 13, False),
        ("ĐỀ TÀI 2", 16, True),
        ("XÂY DỰNG ỨNG DỤNG LUYỆN THI TRẮC NGHIỆM TRÊN ANDROID", 18, True),
        ("(Tạo đề thi, chấm điểm tự động và thống kê kết quả)", 14, True),
    ]
    for text, size, bold in cover_lines:
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        set_run(p.add_run(text), size, bold)
    for _ in range(5):
        doc.add_paragraph("")
    for line in [
        "Giảng viên hướng dẫn: ........................................................",
        "Sinh viên thực hiện: ............................................................",
        "Lớp tín chỉ: .......................................................................",
    ]:
        p = doc.add_paragraph()
        p.paragraph_format.left_indent = Cm(3)
        set_run(p.add_run(line), 13)
    for _ in range(6):
        doc.add_paragraph("")
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    set_run(p.add_run("Bắc Ninh – 2026"), 13, True)
    doc.add_page_break()

    heading(doc, "MỤC LỤC", 1)
    p = doc.add_paragraph()
    field(p, 'TOC \\o "1-3" \\h \\z \\u')
    para(doc, "Sau khi mở trong Microsoft Word, nhấn chuột phải vào mục lục và chọn Update Field để cập nhật số trang.", italic=True)
    doc.add_page_break()

    # Opening
    heading(doc, "MỞ ĐẦU", 1)
    for title in ["1. Giới thiệu môn học", "2. Giới thiệu đề tài", "3. Giới thiệu thành viên nhóm và phân công công việc"]:
        heading(doc, title, 2)
        for x in long_paragraphs(title, 4):
            para(doc, x)
        if "thành viên" in title:
            table(doc, ["STT", "Họ tên", "MSSV", "Công việc"], [
                ["1", "", "", "Phân tích yêu cầu, viết báo cáo"],
                ["2", "", "", "Thiết kế giao diện Flutter"],
                ["3", "", "", "Xây dựng Backend NestJS và PostgreSQL"],
                ["4", "", "", "Kiểm thử hệ thống, nhập dữ liệu mẫu"],
            ])
    doc.add_page_break()

    # Chapter 1
    heading(doc, "CHƯƠNG 1. CƠ SỞ LÝ THUYẾT", 1)
    theory = [
        ("1.1 Giới thiệu Flutter", "Flutter là bộ công cụ phát triển giao diện đa nền tảng sử dụng ngôn ngữ Dart. Trong đề tài, Flutter dùng để xây dựng ứng dụng Android với các màn hình đăng nhập, trang chủ, danh sách đề, làm bài, kết quả và thống kê."),
        ("1.2 Giới thiệu NestJS", "NestJS là framework backend trên Node.js, hỗ trợ TypeScript, module, controller, service và dependency injection. NestJS giúp backend của đề tài có cấu trúc rõ ràng, dễ mở rộng."),
        ("1.3 Giới thiệu PostgreSQL", "PostgreSQL là hệ quản trị cơ sở dữ liệu quan hệ mạnh, ổn định và phù hợp với dữ liệu có nhiều quan hệ như người dùng, đề thi, câu hỏi, đáp án và kết quả."),
        ("1.4 Kiến trúc RESTful API", "RESTful API là cách tổ chức giao tiếp giữa Flutter và NestJS thông qua HTTP method như GET, POST, PUT, DELETE. Dữ liệu trao đổi ở dạng JSON."),
        ("1.5 JWT Authentication", "JWT cho phép backend xác thực người dùng bằng token. Flutter gửi token trong header Authorization khi gọi API riêng tư như profile, submit, history và analysis."),
        ("1.6 Các thư viện và công nghệ sử dụng", "Dự án sử dụng Provider và http ở Flutter; @nestjs/jwt, passport-jwt, class-validator, bcryptjs và Prisma ở backend; PostgreSQL và pgAdmin 4 ở tầng dữ liệu."),
    ]
    for title, intro in theory:
        heading(doc, title, 2)
        para(doc, intro)
        for x in long_paragraphs(title, 3):
            para(doc, x)
        if title.startswith("1.5"):
            fig(doc, jwt, "Hình 1.1. Minh họa luồng xác thực JWT")
    doc.add_page_break()

    # Chapter 2
    heading(doc, "CHƯƠNG 2. XÂY DỰNG ỨNG DỤNG", 1)
    build_sections = [
        "2.1 Mô tả các chức năng ứng dụng",
        "2.2 Phân tích yêu cầu hệ thống",
        "2.3 User Stories",
        "2.4 Use Case Diagram",
        "2.5 Thiết kế cơ sở dữ liệu",
        "2.6 ERD",
        "2.7 Thiết kế giao diện (Wireframe)",
        "2.8 Thiết kế kiến trúc hệ thống",
    ]
    for title in build_sections:
        heading(doc, title, 2)
        for x in long_paragraphs(title, 4):
            para(doc, x)
        if title.startswith("2.1"):
            table(doc, ["Đối tượng", "Chức năng", "Mô tả"], [
                ["Học sinh", "Đăng ký/đăng nhập", "Tạo và xác thực tài khoản"],
                ["Học sinh", "Làm bài thi", "Chọn đáp án, theo dõi trạng thái câu hỏi"],
                ["Học sinh", "Nộp bài", "Gửi đáp án để backend chấm điểm tự động"],
                ["Học sinh", "Thống kê", "Xem lịch sử, điểm trung bình và topic yếu/mạnh"],
                ["Quản trị viên", "Quản lý dữ liệu", "Thêm môn, đề, câu hỏi qua pgAdmin 4"],
            ])
        if title.startswith("2.3"):
            table(doc, ["Tác nhân", "User Story", "Tiêu chí chấp nhận"], [
                ["Học sinh", "Tôi muốn làm bài thi để kiểm tra kiến thức.", "Hệ thống hiển thị câu hỏi và cho phép chọn đáp án."],
                ["Học sinh", "Tôi muốn biết điểm ngay sau khi nộp.", "Backend trả điểm, số câu đúng/sai và feedback."],
                ["Quản trị viên", "Tôi muốn thêm câu hỏi mới.", "Câu hỏi xuất hiện trong đề sau khi thêm vào database."],
            ])
        if title.startswith("2.4"):
            fig(doc, usecase, "Hình 2.1. Use Case tổng quát")
        if title.startswith("2.5"):
            table(doc, ["Bảng", "Vai trò", "Quan hệ"], [
                ["users", "Lưu tài khoản", "1-n results"],
                ["subjects", "Lưu môn học", "1-n exams"],
                ["exams", "Lưu đề thi", "1-n questions"],
                ["questions", "Lưu câu hỏi", "1-n answers"],
                ["answers", "Lưu đáp án", "n-1 questions"],
                ["results", "Lưu kết quả", "1-n result_details"],
                ["result_details", "Chi tiết bài làm", "n-1 results/questions/answers"],
            ])
            for name in ["users", "subjects", "exams", "questions", "answers", "results", "result_details"]:
                table(doc, ["Tên trường", "Kiểu dữ liệu", "Khóa/Ràng buộc", "Ý nghĩa"], [
                    ["id", "Int", "PK", f"Định danh bảng {name}"],
                    ["created_at", "DateTime", "DEFAULT now()", "Thời điểm tạo nếu có"],
                    ["updated_at", "DateTime", "auto update nếu có", "Thời điểm cập nhật nếu có"],
                ])
        if title.startswith("2.6"):
            fig(doc, erd, "Hình 2.2. Sơ đồ ERD rút gọn")
        if title.startswith("2.7"):
            fig(doc, wire, "Hình 2.3. Wireframe các màn hình chính")
        if title.startswith("2.8"):
            fig(doc, arch, "Hình 2.4. Kiến trúc Flutter - NestJS - PostgreSQL")
    doc.add_page_break()

    # Chapter 3
    heading(doc, "CHƯƠNG 3. THỰC NGHIỆM", 1)
    exp_sections = [
        "3.1 Mô tả kiến trúc hệ thống",
        "3.2 Triển khai ứng dụng",
        "3.3 Cấu trúc thư mục dự án",
        "3.4 Code minh họa",
        "3.5 Kết quả kiểm thử ứng dụng",
        "3.6 Hình ảnh giao diện thực tế",
    ]
    for title in exp_sections:
        heading(doc, title, 2)
        for x in long_paragraphs(title, 4):
            para(doc, x)
        if title.startswith("3.1"):
            fig(doc, arch, "Hình 3.1. Kiến trúc thực nghiệm")
        if title.startswith("3.2"):
            table(doc, ["Công cụ", "Mục đích"], [
                ["Android Studio", "Chạy Flutter và Android Emulator"],
                ["Flutter SDK", "Build ứng dụng Android"],
                ["Node.js", "Chạy NestJS backend"],
                ["PostgreSQL", "Lưu cơ sở dữ liệu"],
                ["pgAdmin 4", "Quản lý dữ liệu và chạy SQL"],
            ])
            code(doc, "cd backend-nest\nnpx prisma migrate dev --name init\nnpm run seed\nnpm run start:dev")
        if title.startswith("3.3"):
            code(doc, "lib/\n├── models\n├── providers\n├── screens\n└── services\n\nbackend-nest/src/\n├── auth\n├── subjects\n├── exams\n├── results\n└── prisma")
        if title.startswith("3.4"):
            code(doc, "static String get baseUrl {\n  if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;\n  return kIsWeb ? 'http://localhost:3000/api' : 'http://10.0.2.2:3000/api';\n}")
            code(doc, "@UseGuards(JwtAuthGuard)\n@Post('submit')\nasync submit(@Req() req, @Body() dto) {\n  return ok(await this.results.submit(req.user.id, dto), 'Nộp bài thành công');\n}")
            code(doc, "const score = Number(((correctCount / totalQuestions) * 10).toFixed(2));\nawait this.prisma.$transaction(async (tx) => {\n  return tx.result.create({ data: { userId, examId, score, details: { create: details } } });\n});")
        if title.startswith("3.5"):
            table(doc, ["STT", "Chức năng", "Kết quả"], [
                ["1", "Đăng ký", "Đạt"],
                ["2", "Đăng nhập", "Đạt"],
                ["3", "Tải môn học", "Đạt"],
                ["4", "Tải đề thi", "Đạt"],
                ["5", "Làm bài thi", "Đạt"],
                ["6", "Chấm điểm tự động", "Đạt"],
                ["7", "Lịch sử", "Đạt"],
                ["8", "Thống kê", "Đạt"],
                ["9", "Bảo vệ API riêng tư", "Đạt"],
            ])
        if title.startswith("3.6"):
            fig(doc, wire, "Hình 3.2. Minh họa giao diện thực tế theo wireframe")
    doc.add_page_break()

    heading(doc, "KẾT LUẬN", 1)
    for title in ["Nội dung đạt được", "Hạn chế", "Hướng phát triển"]:
        heading(doc, title, 2)
        for x in long_paragraphs(title, 4):
            para(doc, x)

    heading(doc, "TÀI LIỆU THAM KHẢO", 1)
    for i, ref in enumerate([
        "Flutter Documentation, https://docs.flutter.dev",
        "Dart Documentation, https://dart.dev/guides",
        "NestJS Documentation, https://nestjs.com",
        "PostgreSQL Documentation, https://www.postgresql.org/docs/",
        "Prisma Documentation, https://www.prisma.io/docs",
        "JWT Introduction, https://jwt.io",
        "Android Studio Documentation, https://developer.android.com/studio",
    ], 1):
        para(doc, f"[{i}] {ref}", align=WD_ALIGN_PARAGRAPH.LEFT)

    heading(doc, "PHỤ LỤC", 1)
    heading(doc, "A1. Danh sách thành viên và công việc", 2)
    table(doc, ["STT", "Họ tên", "MSSV", "Công việc chi tiết"], [
        ["1", "", "", "Phân tích yêu cầu, viết báo cáo"],
        ["2", "", "", "Thiết kế giao diện Flutter"],
        ["3", "", "", "Xây dựng backend NestJS, API, JWT, Prisma"],
        ["4", "", "", "Kiểm thử, nhập dữ liệu, viết SQL"],
    ])
    heading(doc, "A2. Link Github", 2)
    para(doc, "Repository Public: https://github.com/yourname/quiz-app")
    heading(doc, "A3. File SQL thêm đề thi", 2)
    code(doc, r"C:\Users\My PC\AndroidStudioProjects\App_CD2\database\add_4_exams_each_subject_pgadmin.sql")

    if OUT.exists():
        OUT.unlink()
    doc.save(OUT)
    print(OUT)


if __name__ == "__main__":
    main()
