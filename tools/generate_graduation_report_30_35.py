from pathlib import Path

from docx import Document
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT, WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Inches, Pt, RGBColor


OUT = Path(r"C:\Users\My PC\Downloads\BaoCao_ChuyenDeTotNghiep2_AppCD2_30_35trang.docx")
IMG_DIR = Path(r"C:\Users\My PC\Downloads\appcd2_report_images")
FONT = "Times New Roman"


def set_run(run, size=13, bold=False, italic=False):
    run.font.name = FONT
    run._element.rPr.rFonts.set(qn("w:eastAsia"), FONT)
    run.font.size = Pt(size)
    run.bold = bold
    run.italic = italic
    run.font.color.rgb = RGBColor(0, 0, 0)


def paragraph(doc, text="", bold=False, italic=False, align=WD_ALIGN_PARAGRAPH.JUSTIFY):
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


def add_field(paragraph, instr):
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


def cell(cell_obj, text, bold=False, center=False):
    cell_obj.text = ""
    p = cell_obj.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER if center else WD_ALIGN_PARAGRAPH.LEFT
    r = p.add_run(str(text))
    set_run(r, size=12, bold=bold)
    cell_obj.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER


def table(doc, headers, rows):
    t = doc.add_table(rows=1, cols=len(headers))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, h in enumerate(headers):
        cell(t.rows[0].cells[i], h, bold=True, center=True)
        shade(t.rows[0].cells[i], "BDD7EE")
    for row in rows:
        cells = t.add_row().cells
        for i, val in enumerate(row):
            cell(cells[i], val)
    doc.add_paragraph("")
    return t


def code(doc, text):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    p.paragraph_format.left_indent = Cm(0.5)
    p.paragraph_format.space_after = Pt(6)
    r = p.add_run(text)
    r.font.name = "Consolas"
    r._element.rPr.rFonts.set(qn("w:eastAsia"), "Consolas")
    r.font.size = Pt(9)


def figure(doc, file_name, caption):
    path = IMG_DIR / file_name
    if path.exists():
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        doc.add_picture(str(path), width=Inches(6.2))
        cap = doc.add_paragraph()
        cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
        r = cap.add_run(caption)
        set_run(r, size=12, italic=True)


def page_break(doc):
    doc.add_page_break()


def write_paras(doc, paras):
    for text in paras:
        paragraph(doc, text)


def standard_paras(topic):
    return [
        f"Nội dung {topic} được trình bày theo định hướng gắn lý thuyết với hệ thống App CD2 đang triển khai. Báo cáo không chỉ mô tả khái niệm mà còn chỉ rõ cách nhóm áp dụng vào ứng dụng luyện thi trắc nghiệm trên Android.",
        f"Khi phân tích {topic}, nhóm chú trọng các tiêu chí: dễ hiểu, dễ triển khai, dễ mở rộng và phù hợp với quy mô học phần Chuyên đề tốt nghiệp 2. Những lựa chọn kỹ thuật đều hướng tới mục tiêu xây dựng được sản phẩm chạy thực tế.",
        f"Về mặt kỹ thuật, {topic} cần bảo đảm dữ liệu được xử lý chính xác, giao tiếp giữa các thành phần nhất quán và hạn chế lỗi phát sinh khi người dùng thao tác liên tục trong quá trình làm bài thi.",
        f"Về mặt thực tiễn, {topic} giúp hệ thống hỗ trợ học sinh luyện tập hiệu quả hơn, biết kết quả ngay sau khi nộp bài và có dữ liệu thống kê để theo dõi tiến bộ học tập theo thời gian.",
    ]


def main():
    doc = Document()
    sec = doc.sections[0]
    sec.top_margin = Cm(2)
    sec.bottom_margin = Cm(2)
    sec.left_margin = Cm(3)
    sec.right_margin = Cm(2)

    for style_name in ["Normal", "Heading 1", "Heading 2", "Heading 3"]:
        style = doc.styles[style_name]
        style.font.name = FONT
        style._element.rPr.rFonts.set(qn("w:eastAsia"), FONT)
    doc.styles["Normal"].font.size = Pt(13)
    doc.styles["Heading 1"].font.size = Pt(16)
    doc.styles["Heading 2"].font.size = Pt(14)
    doc.styles["Heading 3"].font.size = Pt(13)

    header = sec.header.paragraphs[0]
    header.alignment = WD_ALIGN_PARAGRAPH.CENTER
    set_run(header.add_run("Báo cáo Chuyên đề tốt nghiệp 2 - App CD2"), 10, italic=True)
    footer = sec.footer.paragraphs[0]
    footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
    set_run(footer.add_run("Trang "), 10)
    add_field(footer, "PAGE")

    # Cover
    cover = [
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
    for text, size, bold in cover:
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
    for _ in range(5):
        doc.add_paragraph("")
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    set_run(p.add_run("Bắc Ninh – 2026"), 13, bold=True)
    page_break(doc)

    heading(doc, "MỤC LỤC", 1)
    p = doc.add_paragraph()
    add_field(p, 'TOC \\o "1-3" \\h \\z \\u')
    paragraph(doc, "Sau khi mở file bằng Microsoft Word, nhấn chuột phải vào mục lục và chọn Update Field để cập nhật số trang.", italic=True)
    page_break(doc)

    # Main content, intentionally split into compact report pages.
    heading(doc, "MỞ ĐẦU", 1)
    heading(doc, "1. Giới thiệu môn học", 2)
    write_paras(doc, [
        "Học phần Chuyên đề tốt nghiệp 2 là học phần có tính tổng hợp, giúp sinh viên vận dụng kiến thức đã học vào một sản phẩm phần mềm cụ thể. Thay vì chỉ dừng ở các bài thực hành nhỏ, sinh viên cần phân tích bài toán, lựa chọn công nghệ, thiết kế cơ sở dữ liệu, xây dựng ứng dụng và đánh giá kết quả thực nghiệm.",
        "Mục tiêu của học phần là rèn luyện tư duy phát triển phần mềm theo quy trình tương đối hoàn chỉnh. Sinh viên được tiếp cận các công việc gần với thực tế như khảo sát yêu cầu, thiết kế kiến trúc, viết API, xây dựng giao diện, kiểm thử chức năng và trình bày tài liệu kỹ thuật.",
        "Trong ngành Công nghệ thông tin, năng lực kết nối giữa lý thuyết và triển khai là rất quan trọng. Học phần này tạo cơ hội để sinh viên chứng minh khả năng phối hợp nhiều công nghệ trong một hệ thống thống nhất.",
        "Thông qua đề tài App CD2, sinh viên vận dụng kiến thức lập trình di động, backend API, cơ sở dữ liệu quan hệ, xác thực người dùng và xử lý nghiệp vụ chấm điểm tự động.",
    ])
    page_break(doc)

    heading(doc, "2. Giới thiệu đề tài", 2)
    write_paras(doc, [
        "Đề tài “Xây dựng ứng dụng luyện thi trắc nghiệm trên Android” hướng đến việc xây dựng một hệ thống hỗ trợ học sinh luyện tập kiến thức thông qua các đề thi trắc nghiệm. Ứng dụng có các chức năng chính như đăng ký, đăng nhập, chọn môn, chọn đề, làm bài, nộp bài, xem điểm và xem thống kê học tập.",
        "Lý do chọn đề tài xuất phát từ nhu cầu ôn luyện trắc nghiệm ngày càng phổ biến. Học sinh cần công cụ luyện đề nhanh, chấm điểm tức thì và có thể theo dõi tiến độ học tập của bản thân theo thời gian.",
        "Bài toán đặt ra là cần quản lý được ngân hàng môn học, đề thi, câu hỏi, đáp án; tổ chức quá trình làm bài trên thiết bị Android; tính điểm tự động; lưu lịch sử; phân tích chủ đề học sinh còn yếu.",
        "Ứng dụng sử dụng Flutter cho frontend mobile, NestJS cho backend API và PostgreSQL làm cơ sở dữ liệu. Cách chia tách này giúp hệ thống rõ ràng, dễ bảo trì và phù hợp với định hướng phát triển sản phẩm thực tế.",
    ])
    heading(doc, "3. Thành viên nhóm và phân công", 2)
    table(doc, ["STT", "Họ tên", "MSSV", "Công việc"], [
        ["1", "", "", "Phân tích yêu cầu, viết báo cáo"],
        ["2", "", "", "Thiết kế giao diện Flutter"],
        ["3", "", "", "Xây dựng Backend NestJS và PostgreSQL"],
        ["4", "", "", "Kiểm thử hệ thống, nhập dữ liệu mẫu"],
    ])
    page_break(doc)

    heading(doc, "CHƯƠNG 1. CƠ SỞ LÝ THUYẾT", 1)
    theory_sections = [
        ("1.1 Giới thiệu Flutter", "Flutter là framework phát triển giao diện đa nền tảng do Google phát triển, sử dụng ngôn ngữ Dart. Trong đề tài, Flutter được dùng để xây dựng ứng dụng Android với giao diện thân thiện, tốc độ phản hồi tốt và khả năng kết nối API linh hoạt."),
        ("1.2 Kiến trúc Widget trong Flutter", "Flutter xây dựng giao diện bằng cây Widget. StatelessWidget phù hợp với giao diện ít thay đổi, còn StatefulWidget phù hợp với các màn hình có trạng thái như chọn đáp án, đếm thời gian và cập nhật tiến độ làm bài."),
        ("1.3 Giới thiệu NestJS", "NestJS là framework backend trên Node.js, hỗ trợ TypeScript, module, controller, service và dependency injection. Đây là lựa chọn phù hợp cho REST API có cấu trúc rõ ràng."),
        ("1.4 Controller, Service và Dependency Injection", "Controller nhận request HTTP, Service xử lý nghiệp vụ, còn Dependency Injection giúp quản lý phụ thuộc giữa các thành phần. Cách tổ chức này làm backend dễ mở rộng."),
        ("1.5 Giới thiệu PostgreSQL", "PostgreSQL là hệ quản trị cơ sở dữ liệu quan hệ mạnh và ổn định. Dữ liệu đề tài có nhiều quan hệ như môn học, đề thi, câu hỏi, đáp án và kết quả nên PostgreSQL là lựa chọn hợp lý."),
        ("1.6 RESTful API", "RESTful API giúp Flutter và backend giao tiếp thông qua HTTP. Các phương thức GET, POST, PUT, DELETE biểu diễn các thao tác lấy, tạo, cập nhật và xóa dữ liệu."),
        ("1.7 JWT Authentication", "JWT cho phép backend cấp token sau khi đăng nhập. Flutter gửi token trong header Authorization để truy cập các API riêng tư như hồ sơ, lịch sử và nộp bài."),
        ("1.8 Thư viện sử dụng", "Dự án sử dụng Provider và http ở Flutter; @nestjs/jwt, passport-jwt, bcryptjs, class-validator và Prisma ở backend; PostgreSQL và pgAdmin 4 ở tầng dữ liệu."),
    ]
    for i, (title, intro) in enumerate(theory_sections):
        heading(doc, title, 2)
        paragraph(doc, intro)
        write_paras(doc, standard_paras(title)[:3])
        if title.startswith("1.7"):
            figure(doc, "jwt.png", "Hình 1.1. Luồng xác thực JWT")
        if i in [1, 3, 5, 7]:
            page_break(doc)

    heading(doc, "CHƯƠNG 2. XÂY DỰNG ỨNG DỤNG", 1)
    build_sections = [
        ("2.1 Mô tả chức năng người dùng", [
            ["Đăng ký", "Tạo tài khoản học sinh bằng tên, email, mật khẩu"],
            ["Đăng nhập", "Xác thực tài khoản và nhận JWT token"],
            ["Chọn môn", "Xem Toán, Vật lý, Hóa học, Tiếng Anh"],
            ["Làm bài", "Chọn đáp án cho từng câu hỏi"],
            ["Nộp bài", "Backend chấm điểm tự động"],
            ["Thống kê", "Xem lịch sử và phân tích topic yếu/mạnh"],
        ]),
        ("2.2 Chức năng quản trị", [
            ["Quản lý môn học", "Thêm/sửa môn học trong PostgreSQL"],
            ["Quản lý đề thi", "Tạo đề theo từng môn"],
            ["Quản lý câu hỏi", "Thêm nội dung, topic và giải thích"],
            ["Quản lý đáp án", "Đánh dấu đúng một đáp án đúng cho mỗi câu"],
        ]),
        ("2.3 Yêu cầu chức năng", [
            ["Auth", "Đăng ký, đăng nhập, lấy hồ sơ"],
            ["Exam", "Danh sách môn, danh sách đề, danh sách câu hỏi"],
            ["Result", "Nộp bài, chấm điểm, lịch sử, phân tích"],
        ]),
        ("2.4 Yêu cầu phi chức năng", [
            ["Hiệu năng", "API phản hồi nhanh với dữ liệu luyện thi vừa phải"],
            ["Bảo mật", "Không lộ đáp án đúng trước khi nộp"],
            ["Mở rộng", "Có thể thêm đề/câu hỏi bằng pgAdmin 4"],
            ["Ổn định", "Lưu kết quả bằng transaction"],
        ]),
    ]
    for title, rows in build_sections:
        heading(doc, title, 2)
        write_paras(doc, standard_paras(title)[:3])
        table(doc, ["Hạng mục", "Mô tả"], rows)
        page_break(doc)

    heading(doc, "2.5 User Stories", 2)
    table(doc, ["Tác nhân", "User Story", "Tiêu chí chấp nhận"], [
        ["Học sinh", "Tôi muốn đăng nhập để lưu kết quả học tập.", "Đăng nhập đúng trả token và vào trang chủ."],
        ["Học sinh", "Tôi muốn làm đề thi để kiểm tra kiến thức.", "Hiển thị câu hỏi và cho chọn đáp án."],
        ["Học sinh", "Tôi muốn biết điểm ngay sau khi nộp.", "Hệ thống trả điểm và feedback."],
        ["Quản trị viên", "Tôi muốn thêm câu hỏi mới.", "Câu hỏi xuất hiện trong app sau khi thêm vào database."],
    ])
    write_paras(doc, standard_paras("User Stories"))
    page_break(doc)

    heading(doc, "2.6 Use Case Diagram", 2)
    figure(doc, "usecase.png", "Hình 2.1. Use Case tổng quát")
    write_paras(doc, standard_paras("Use Case Diagram"))
    page_break(doc)

    heading(doc, "2.7 Thiết kế cơ sở dữ liệu", 2)
    table(doc, ["Bảng", "Vai trò", "Quan hệ chính"], [
        ["users", "Lưu tài khoản", "users 1-n results"],
        ["subjects", "Lưu môn học", "subjects 1-n exams"],
        ["exams", "Lưu đề thi", "exams 1-n questions"],
        ["questions", "Lưu câu hỏi", "questions 1-n answers"],
        ["answers", "Lưu đáp án", "answers n-1 questions"],
        ["results", "Lưu kết quả", "results 1-n result_details"],
        ["result_details", "Chi tiết bài làm", "n-1 results/questions/answers"],
    ])
    write_paras(doc, standard_paras("thiết kế cơ sở dữ liệu"))
    page_break(doc)

    for db_title, rows in [
        ("2.7.1 Bảng users, subjects, exams", [
            ["users.id", "Int", "PK", "ID người dùng"],
            ["users.email", "String", "UNIQUE", "Email đăng nhập"],
            ["subjects.name", "String", "NOT NULL", "Tên môn học"],
            ["exams.subject_id", "Int", "FK", "Đề thuộc môn nào"],
            ["exams.difficulty", "Enum", "easy/medium/hard", "Độ khó"],
        ]),
        ("2.7.2 Bảng questions, answers", [
            ["questions.exam_id", "Int", "FK", "Câu hỏi thuộc đề"],
            ["questions.topic", "String", "NULL", "Chủ đề kiến thức"],
            ["questions.content", "String", "NOT NULL", "Nội dung câu hỏi"],
            ["answers.question_id", "Int", "FK", "Đáp án thuộc câu hỏi"],
            ["answers.is_correct", "Boolean", "DEFAULT false", "Đáp án đúng/sai"],
        ]),
        ("2.7.3 Bảng results, result_details", [
            ["results.user_id", "Int", "FK", "Người làm bài"],
            ["results.exam_id", "Int", "FK", "Đề đã làm"],
            ["results.score", "Decimal", "DEFAULT", "Điểm thang 10"],
            ["result_details.selected_answer_id", "Int?", "FK", "Đáp án đã chọn"],
            ["result_details.is_correct", "Boolean", "DEFAULT false", "Câu đúng/sai"],
        ]),
    ]:
        heading(doc, db_title, 3)
        table(doc, ["Tên trường", "Kiểu", "Ràng buộc", "Ý nghĩa"], rows)
        write_paras(doc, standard_paras(db_title)[:2])
        page_break(doc)

    heading(doc, "2.8 ERD", 2)
    figure(doc, "erd.png", "Hình 2.2. Sơ đồ ERD rút gọn")
    write_paras(doc, standard_paras("ERD"))
    page_break(doc)

    heading(doc, "2.9 Thiết kế giao diện Wireframe", 2)
    figure(doc, "wireframes.png", "Hình 2.3. Wireframe các màn hình chính")
    write_paras(doc, standard_paras("thiết kế giao diện"))
    page_break(doc)

    heading(doc, "2.10 Thiết kế kiến trúc hệ thống", 2)
    figure(doc, "architecture.png", "Hình 2.4. Kiến trúc Flutter - NestJS - PostgreSQL")
    write_paras(doc, standard_paras("thiết kế kiến trúc hệ thống"))
    page_break(doc)

    heading(doc, "CHƯƠNG 3. THỰC NGHIỆM", 1)
    exp_sections = [
        "3.1 Mô tả kiến trúc thực nghiệm",
        "3.2 Môi trường phát triển",
        "3.3 Cấu trúc thư mục Flutter",
        "3.4 Cấu trúc thư mục NestJS",
        "3.5 Code minh họa Model và API",
        "3.6 Code minh họa JWT Authentication",
        "3.7 Code minh họa Flutter ApiService",
        "3.8 Kết quả kiểm thử",
        "3.9 Hình ảnh giao diện thực tế",
    ]
    for title in exp_sections:
        heading(doc, title, 2)
        write_paras(doc, standard_paras(title)[:3])
        if title.startswith("3.1"):
            figure(doc, "architecture.png", "Hình 3.1. Kiến trúc thực nghiệm")
        if title.startswith("3.2"):
            table(doc, ["Công cụ", "Mục đích"], [
                ["Android Studio", "Chạy Flutter và Android Emulator"],
                ["Flutter SDK", "Build ứng dụng Android"],
                ["Node.js", "Chạy backend NestJS"],
                ["PostgreSQL", "Lưu cơ sở dữ liệu"],
                ["pgAdmin 4", "Quản lý dữ liệu"],
            ])
        if title.startswith("3.3"):
            code(doc, "lib/\n├── models\n├── providers\n├── screens\n└── services")
        if title.startswith("3.4"):
            code(doc, "backend-nest/src/\n├── auth\n├── subjects\n├── exams\n├── results\n└── prisma")
        if title.startswith("3.5"):
            code(doc, "model Exam {\n  id        Int @id @default(autoincrement())\n  subjectId Int @map(\"subject_id\")\n  title     String\n  questions Question[]\n}")
        if title.startswith("3.6"):
            code(doc, "@UseGuards(JwtAuthGuard)\n@Get('profile')\nasync profile(@Req() req) {\n  return ok(await this.auth.profile(req.user.id));\n}")
        if title.startswith("3.7"):
            code(doc, "return kIsWeb ? 'http://localhost:3000/api' : 'http://10.0.2.2:3000/api';")
        if title.startswith("3.8"):
            table(doc, ["STT", "Chức năng", "Kết quả"], [
                ["1", "Đăng ký", "Đạt"],
                ["2", "Đăng nhập", "Đạt"],
                ["3", "Tải môn học", "Đạt"],
                ["4", "Tải đề thi", "Đạt"],
                ["5", "Làm bài", "Đạt"],
                ["6", "Chấm điểm tự động", "Đạt"],
                ["7", "Thống kê", "Đạt"],
            ])
        if title.startswith("3.9"):
            figure(doc, "wireframes.png", "Hình 3.2. Minh họa giao diện thực tế")
        page_break(doc)

    heading(doc, "KẾT LUẬN", 1)
    for title in ["Nội dung đạt được", "Hạn chế", "Hướng phát triển"]:
        heading(doc, title, 2)
        write_paras(doc, standard_paras(title))
    page_break(doc)

    heading(doc, "TÀI LIỆU THAM KHẢO", 1)
    refs = [
        "Flutter Documentation, https://docs.flutter.dev",
        "Dart Documentation, https://dart.dev/guides",
        "NestJS Documentation, https://nestjs.com",
        "PostgreSQL Documentation, https://www.postgresql.org/docs/",
        "Prisma Documentation, https://www.prisma.io/docs",
        "JWT Introduction, https://jwt.io",
        "Android Studio Documentation, https://developer.android.com/studio",
    ]
    for i, ref in enumerate(refs, 1):
        paragraph(doc, f"[{i}] {ref}", align=WD_ALIGN_PARAGRAPH.LEFT)
    page_break(doc)

    heading(doc, "PHỤ LỤC", 1)
    heading(doc, "A1. Danh sách thành viên và công việc", 2)
    table(doc, ["STT", "Họ tên", "MSSV", "Công việc chi tiết"], [
        ["1", "", "", "Phân tích yêu cầu, viết báo cáo"],
        ["2", "", "", "Thiết kế giao diện Flutter"],
        ["3", "", "", "Xây dựng backend NestJS, API, Prisma"],
        ["4", "", "", "Kiểm thử, nhập dữ liệu, viết SQL"],
    ])
    heading(doc, "A2. Link Github", 2)
    paragraph(doc, "Repository Public: https://github.com/yourname/quiz-app")
    heading(doc, "A3. File SQL thêm đề thi", 2)
    code(doc, r"C:\Users\My PC\AndroidStudioProjects\App_CD2\database\add_4_exams_each_subject_pgadmin.sql")

    if OUT.exists():
        OUT.unlink()
    doc.save(OUT)
    print(OUT)


if __name__ == "__main__":
    main()
