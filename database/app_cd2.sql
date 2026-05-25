-- ============================================================
-- DATABASE: app_cd2
-- Ứng dụng Luyện Thi Cấp 3
-- ============================================================

CREATE DATABASE IF NOT EXISTS app_cd2 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE app_cd2;

-- ============================================================
-- BẢNG: users
-- ============================================================
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    avatar VARCHAR(255) DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================================
-- BẢNG: subjects (Môn học)
-- ============================================================
CREATE TABLE subjects (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    icon VARCHAR(50) DEFAULT NULL,       -- tên icon hoặc emoji
    color VARCHAR(20) DEFAULT '#2196F3', -- màu hiển thị
    description TEXT DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- BẢNG: exams (Đề thi)
-- ============================================================
CREATE TABLE exams (
    id INT AUTO_INCREMENT PRIMARY KEY,
    subject_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT DEFAULT NULL,
    duration_minutes INT DEFAULT 45,     -- thời gian làm bài (phút)
    total_questions INT DEFAULT 0,
    difficulty ENUM('easy','medium','hard') DEFAULT 'medium',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE
);

-- ============================================================
-- BẢNG: questions (Câu hỏi)
-- ============================================================
CREATE TABLE questions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    exam_id INT NOT NULL,
    topic VARCHAR(150) DEFAULT NULL,     -- chủ đề/phần kiến thức (để phân tích)
    content TEXT NOT NULL,               -- nội dung câu hỏi
    explanation TEXT DEFAULT NULL,       -- giải thích đáp án đúng
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE
);

-- ============================================================
-- BẢNG: answers (Đáp án)
-- ============================================================
CREATE TABLE answers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    question_id INT NOT NULL,
    content TEXT NOT NULL,               -- nội dung đáp án
    is_correct TINYINT(1) DEFAULT 0,     -- 1 = đúng, 0 = sai
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
);

-- ============================================================
-- BẢNG: results (Kết quả bài thi)
-- ============================================================
CREATE TABLE results (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    exam_id INT NOT NULL,
    score DECIMAL(5,2) DEFAULT 0,        -- điểm số (thang 10)
    total_questions INT DEFAULT 0,
    correct_answers INT DEFAULT 0,
    wrong_answers INT DEFAULT 0,
    duration_seconds INT DEFAULT 0,      -- thời gian thực tế làm bài (giây)
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE
);

-- ============================================================
-- BẢNG: result_details (Chi tiết từng câu trong bài thi)
-- ============================================================
CREATE TABLE result_details (
    id INT AUTO_INCREMENT PRIMARY KEY,
    result_id INT NOT NULL,
    question_id INT NOT NULL,
    selected_answer_id INT DEFAULT NULL, -- đáp án user chọn (NULL = bỏ qua)
    is_correct TINYINT(1) DEFAULT 0,
    FOREIGN KEY (result_id) REFERENCES results(id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE,
    FOREIGN KEY (selected_answer_id) REFERENCES answers(id) ON DELETE SET NULL
);

-- ============================================================
-- DỮ LIỆU MẪU
-- ============================================================

-- Users (password = "123456" được hash bằng bcrypt)
INSERT INTO users (name, email, password) VALUES
('Nguyễn Văn An', 'an@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'),
('Trần Thị Bình', 'binh@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi');

-- Subjects
INSERT INTO subjects (name, icon, color, description) VALUES
('Toán học', '📐', '#1565C0', 'Đại số, Hình học, Giải tích'),
('Vật lý', '⚡', '#00838F', 'Cơ học, Điện học, Quang học'),
('Hóa học', '🧪', '#2E7D32', 'Hóa vô cơ, Hóa hữu cơ'),
('Tiếng Anh', '📖', '#6A1B9A', 'Ngữ pháp, Từ vựng, Đọc hiểu');

-- Exams
INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty) VALUES
(1, 'Đề Toán - Hàm Số và Đạo Hàm', 'Kiểm tra kiến thức về hàm số bậc nhất, bậc hai và đạo hàm cơ bản', 30, 5, 'medium'),
(1, 'Đề Toán - Hình Học Không Gian', 'Các bài toán về hình học không gian lớp 12', 30, 5, 'hard'),
(2, 'Đề Lý - Dao Động Cơ', 'Kiểm tra kiến thức về dao động điều hòa, con lắc', 30, 5, 'medium'),
(2, 'Đề Lý - Điện Xoay Chiều', 'Mạch RLC, cộng hưởng điện', 30, 5, 'hard'),
(3, 'Đề Hóa - Este và Lipit', 'Tính chất hóa học của este, chất béo', 30, 5, 'medium'),
(3, 'Đề Hóa - Amin và Aminoaxit', 'Cấu trúc và phản ứng của amin, aminoaxit', 30, 5, 'medium'),
(4, 'Đề Anh - Ngữ Pháp Cơ Bản', 'Thì động từ, câu điều kiện, mệnh đề quan hệ', 30, 5, 'easy'),
(4, 'Đề Anh - Reading Comprehension', 'Đọc hiểu đoạn văn tiếng Anh', 30, 5, 'medium');

-- ============================================================
-- QUESTIONS & ANSWERS: Đề Toán 1 (exam_id = 1)
-- ============================================================
INSERT INTO questions (exam_id, topic, content, explanation) VALUES
(1, 'Hàm số', 'Hàm số y = x² - 4x + 3 đạt giá trị nhỏ nhất tại x = ?', 'Đây là hàm bậc 2 có a=1>0, đỉnh tại x = -b/2a = 4/2 = 2'),
(1, 'Đạo hàm', 'Đạo hàm của hàm số f(x) = 3x³ - 2x² + x - 5 là:', 'f\'(x) = 9x² - 4x + 1'),
(1, 'Hàm số', 'Đồ thị hàm số y = 2x + 1 đi qua điểm nào sau đây?', 'Thay tọa độ vào phương trình: (1, 3) thỏa mãn y = 2(1)+1 = 3'),
(1, 'Phương trình', 'Phương trình x² - 5x + 6 = 0 có nghiệm là:', 'Phân tích: (x-2)(x-3)=0 → x=2 hoặc x=3'),
(1, 'Đạo hàm', 'Hàm số f(x) = sin(2x) có đạo hàm là:', 'f\'(x) = 2cos(2x) theo công thức đạo hàm hàm hợp');

-- Đáp án cho câu 1
INSERT INTO answers (question_id, content, is_correct) VALUES
(1, 'x = 1', 0), (1, 'x = 2', 1), (1, 'x = 3', 0), (1, 'x = 4', 0);
-- Đáp án cho câu 2
INSERT INTO answers (question_id, content, is_correct) VALUES
(2, '9x² - 4x + 1', 1), (2, '9x² + 4x + 1', 0), (2, '3x² - 4x + 1', 0), (2, '9x² - 4x - 1', 0);
-- Đáp án cho câu 3
INSERT INTO answers (question_id, content, is_correct) VALUES
(3, '(0, 1)', 0), (3, '(1, 3)', 1), (3, '(2, 3)', 0), (3, '(-1, -1)', 0);
-- Đáp án cho câu 4
INSERT INTO answers (question_id, content, is_correct) VALUES
(4, 'x = 1 và x = 6', 0), (4, 'x = 2 và x = 3', 1), (4, 'x = -2 và x = -3', 0), (4, 'x = 1 và x = 5', 0);
-- Đáp án cho câu 5
INSERT INTO answers (question_id, content, is_correct) VALUES
(5, 'cos(2x)', 0), (5, '2cos(2x)', 1), (5, '-2cos(2x)', 0), (5, '-cos(2x)', 0);

-- ============================================================
-- QUESTIONS & ANSWERS: Đề Lý - Dao Động Cơ (exam_id = 3)
-- ============================================================
INSERT INTO questions (exam_id, topic, content, explanation) VALUES
(3, 'Dao động điều hòa', 'Một vật dao động điều hòa với biên độ A = 5cm, chu kỳ T = 2s. Tần số dao động là:', 'f = 1/T = 1/2 = 0,5 Hz'),
(3, 'Con lắc đơn', 'Con lắc đơn có chiều dài l = 1m. Lấy g = 10 m/s². Chu kỳ dao động là:', 'T = 2π√(l/g) = 2π√(1/10) ≈ 2 giây'),
(3, 'Dao động điều hòa', 'Phương trình dao động x = 4cos(2πt + π/3) cm. Biên độ của dao động là:', 'Biên độ A là hệ số trước cosine: A = 4 cm'),
(3, 'Năng lượng dao động', 'Trong dao động điều hòa, khi vật qua vị trí cân bằng thì:', 'Tại VTCB: vận tốc cực đại, gia tốc bằng 0, thế năng bằng 0, động năng cực đại'),
(3, 'Con lắc lò xo', 'Con lắc lò xo nằm ngang có k = 100 N/m, m = 0,25 kg. Chu kỳ dao động là:', 'T = 2π√(m/k) = 2π√(0,25/100) = 2π×0,05 = 0,314 s ≈ 0,3 s');

INSERT INTO answers (question_id, content, is_correct) VALUES
(6, '0,25 Hz', 0), (6, '0,5 Hz', 1), (6, '1 Hz', 0), (6, '2 Hz', 0);
INSERT INTO answers (question_id, content, is_correct) VALUES
(7, '1 giây', 0), (7, '2 giây', 1), (7, '3 giây', 0), (7, 'π giây', 0);
INSERT INTO answers (question_id, content, is_correct) VALUES
(8, '2 cm', 0), (8, '4 cm', 1), (8, '6 cm', 0), (8, '8 cm', 0);
INSERT INTO answers (question_id, content, is_correct) VALUES
(9, 'Vận tốc bằng 0, gia tốc cực đại', 0),
(9, 'Động năng cực đại, thế năng bằng 0', 1),
(9, 'Thế năng cực đại, động năng bằng 0', 0),
(9, 'Cả động năng và thế năng đều cực đại', 0);
INSERT INTO answers (question_id, content, is_correct) VALUES
(10, '0,1 s', 0), (10, '0,314 s', 1), (10, '0,5 s', 0), (10, '1 s', 0);

-- ============================================================
-- QUESTIONS & ANSWERS: Đề Hóa - Este và Lipit (exam_id = 5)
-- ============================================================
INSERT INTO questions (exam_id, topic, content, explanation) VALUES
(5, 'Este', 'Este là sản phẩm phản ứng giữa:', 'Este được tạo thành từ phản ứng este hóa giữa axit và ancol'),
(5, 'Este', 'Công thức chung của este no, đơn chức, mạch hở là:', 'Este no đơn chức mạch hở có dạng CnH2nO2 (n≥2)'),
(5, 'Phản ứng thủy phân', 'Phản ứng thủy phân este trong môi trường kiềm gọi là:', 'Phản ứng xà phòng hóa là thủy phân este trong kiềm'),
(5, 'Lipit', 'Chất béo là:', 'Chất béo là trieste của glycerol với các axit béo'),
(5, 'Lipit', 'Dầu thực vật khác mỡ động vật ở điểm nào?', 'Dầu thực vật chứa nhiều axit béo không no, mỡ động vật chứa nhiều axit béo no');

INSERT INTO answers (question_id, content, is_correct) VALUES
(11, 'Axit và bazơ', 0), (11, 'Axit và ancol', 1), (11, 'Ancol và bazơ', 0), (11, 'Hai ancol', 0);
INSERT INTO answers (question_id, content, is_correct) VALUES
(12, 'CnH2n+2O2', 0), (12, 'CnH2nO2', 1), (12, 'CnH2n-2O2', 0), (12, 'CnH2nO', 0);
INSERT INTO answers (question_id, content, is_correct) VALUES
(13, 'Phản ứng este hóa', 0), (13, 'Phản ứng xà phòng hóa', 1), (13, 'Phản ứng trung hòa', 0), (13, 'Phản ứng oxi hóa', 0);
INSERT INTO answers (question_id, content, is_correct) VALUES
(14, 'Muối của axit béo', 0),
(14, 'Trieste của glycerol với axit béo', 1),
(14, 'Dieste của glycerol', 0),
(14, 'Monoeste của glycerol', 0);
INSERT INTO answers (question_id, content, is_correct) VALUES
(15, 'Trạng thái vật lý', 0),
(15, 'Mức độ no của axit béo', 1),
(15, 'Màu sắc', 0),
(15, 'Khả năng tan trong nước', 0);

-- ============================================================
-- QUESTIONS & ANSWERS: Đề Anh - Ngữ Pháp (exam_id = 7)
-- ============================================================
INSERT INTO questions (exam_id, topic, content, explanation) VALUES
(7, 'Thì hiện tại hoàn thành', 'She _____ in Hanoi for 5 years.', 'Dùng Present Perfect với "for" để diễn tả hành động kéo dài đến hiện tại'),
(7, 'Câu điều kiện', 'If I _____ rich, I would travel the world.', 'Câu điều kiện loại 2: If + V-pt, would + V (điều kiện không có thật ở hiện tại)'),
(7, 'Mệnh đề quan hệ', 'The book _____ I bought yesterday is very interesting.', 'Mệnh đề quan hệ thay thế tân ngữ, dùng "which" hoặc "that"'),
(7, 'Từ vựng', 'What is the synonym of "happy"?', '"Joyful" là từ đồng nghĩa với "happy"'),
(7, 'Thì quá khứ đơn', 'They _____ to school by bus last week.', 'Thì quá khứ đơn với "last week": went (V-pt của go)');

INSERT INTO answers (question_id, content, is_correct) VALUES
(16, 'live', 0), (16, 'lives', 0), (16, 'has lived', 1), (16, 'lived', 0);
INSERT INTO answers (question_id, content, is_correct) VALUES
(17, 'am', 0), (17, 'were', 1), (17, 'was', 0), (17, 'be', 0);
INSERT INTO answers (question_id, content, is_correct) VALUES
(18, 'who', 0), (18, 'whom', 0), (18, 'which', 1), (18, 'whose', 0);
INSERT INTO answers (question_id, content, is_correct) VALUES
(19, 'Sad', 0), (19, 'Angry', 0), (19, 'Joyful', 1), (19, 'Tired', 0);
INSERT INTO answers (question_id, content, is_correct) VALUES
(20, 'go', 0), (20, 'goes', 0), (20, 'went', 1), (20, 'going', 0);
