-- Them 4 de cho moi mon hoc trong PostgreSQL / pgAdmin 4.
-- Cach dung:
-- 1. Mo pgAdmin 4 > database app_cd2 > Query Tool.
-- 2. Dan toan bo noi dung file nay vao.
-- 3. Bam Execute / F5.
--
-- Luu y: File nay them du lieu moi, khong xoa du lieu cu.

DO $$
DECLARE
  math_id int;
  physics_id int;
  chemistry_id int;
  english_id int;
  exam_id int;
  question_id int;
BEGIN
  SELECT id INTO math_id FROM subjects WHERE name = 'Toán học' LIMIT 1;
  SELECT id INTO physics_id FROM subjects WHERE name = 'Vật lý' LIMIT 1;
  SELECT id INTO chemistry_id FROM subjects WHERE name = 'Hóa học' LIMIT 1;
  SELECT id INTO english_id FROM subjects WHERE name = 'Tiếng Anh' LIMIT 1;

  IF math_id IS NULL OR physics_id IS NULL OR chemistry_id IS NULL OR english_id IS NULL THEN
    RAISE EXCEPTION 'Chua co du 4 mon hoc: Toan hoc, Vat ly, Hoa hoc, Tieng Anh';
  END IF;

  -- =========================================================
  -- TOAN HOC - DE 1
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (math_id, 'Đề Toán - Logarit cơ bản', 'Luyện tập logarit, lũy thừa và phương trình logarit', 30, 5, 'medium')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Logarit', 'log2(8) bằng bao nhiêu?', 'Vì 2^3 = 8 nên log2(8) = 3.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '2', false), (question_id, '3', true), (question_id, '4', false), (question_id, '8', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Logarit', 'Điều kiện xác định của log3(x - 1) là gì?', 'Biểu thức trong logarit phải dương: x - 1 > 0.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'x > 1', true), (question_id, 'x >= 1', false), (question_id, 'x < 1', false), (question_id, 'x khác 1', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Lũy thừa', '2^5 bằng bao nhiêu?', '2^5 = 32.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '16', false), (question_id, '25', false), (question_id, '32', true), (question_id, '64', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Logarit', 'log10(1000) bằng bao nhiêu?', '10^3 = 1000 nên log10(1000) = 3.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '2', false), (question_id, '3', true), (question_id, '10', false), (question_id, '100', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Phương trình logarit', 'Nghiệm của log2(x) = 4 là:', 'log2(x) = 4 tương đương x = 2^4 = 16.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '4', false), (question_id, '8', false), (question_id, '16', true), (question_id, '32', false);

  -- =========================================================
  -- TOAN HOC - DE 2
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (math_id, 'Đề Toán - Tích phân cơ bản', 'Luyện tập nguyên hàm và tích phân mức cơ bản', 30, 5, 'medium')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Nguyên hàm', 'Nguyên hàm của f(x) = 2x là:', 'Nguyên hàm của 2x là x^2 + C.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'x^2 + C', true), (question_id, '2 + C', false), (question_id, '2x^2 + C', false), (question_id, 'x + C', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Tích phân', 'Tích phân từ 0 đến 1 của 1 dx bằng:', 'Diện tích đoạn dài 1 nên bằng 1.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '0', false), (question_id, '1', true), (question_id, '2', false), (question_id, '-1', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Nguyên hàm', 'Nguyên hàm của cos(x) là:', 'Đạo hàm của sin(x) là cos(x).')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'sin(x) + C', true), (question_id, '-sin(x) + C', false), (question_id, 'tan(x) + C', false), (question_id, '-cos(x) + C', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Tích phân', 'Tích phân từ 0 đến 2 của x dx bằng:', '∫x dx = x^2/2, thay 0 đến 2 được 2.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '1', false), (question_id, '2', true), (question_id, '3', false), (question_id, '4', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Nguyên hàm', 'Nguyên hàm của 3x^2 là:', 'Nguyên hàm của 3x^2 là x^3 + C.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'x^3 + C', true), (question_id, '3x^3 + C', false), (question_id, '6x + C', false), (question_id, 'x^2 + C', false);

  -- =========================================================
  -- TOAN HOC - DE 3
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (math_id, 'Đề Toán - Số phức', 'Luyện tập phép toán và môđun số phức', 30, 5, 'medium')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Số phức', 'Phần thực của z = 3 + 4i là:', 'Phần thực là hệ số không chứa i.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '3', true), (question_id, '4', false), (question_id, 'i', false), (question_id, '7', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Số phức', 'Phần ảo của z = 3 + 4i là:', 'Phần ảo là 4.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '3', false), (question_id, '4', true), (question_id, '7', false), (question_id, 'i', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Môđun số phức', 'Môđun của z = 3 + 4i là:', '|z| = sqrt(3^2 + 4^2) = 5.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '3', false), (question_id, '4', false), (question_id, '5', true), (question_id, '7', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Cộng số phức', '(1 + 2i) + (3 + i) bằng:', 'Cộng phần thực và phần ảo: 4 + 3i.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '4 + 3i', true), (question_id, '3 + 4i', false), (question_id, '4 + i', false), (question_id, '2 + 5i', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Số phức liên hợp', 'Số phức liên hợp của 2 - 5i là:', 'Đổi dấu phần ảo.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '2 + 5i', true), (question_id, '-2 - 5i', false), (question_id, '5 + 2i', false), (question_id, '-2 + 5i', false);

  -- =========================================================
  -- TOAN HOC - DE 4
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (math_id, 'Đề Toán - Hình học Oxyz', 'Luyện tập tọa độ không gian Oxyz', 30, 5, 'hard')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Tọa độ điểm', 'Điểm A(1,2,3) có tung độ là:', 'Tung độ là tọa độ y.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '1', false), (question_id, '2', true), (question_id, '3', false), (question_id, '6', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Vectơ', 'Vectơ AB với A(1,1,1), B(2,3,4) là:', 'AB = B - A = (1,2,3).')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '(1,2,3)', true), (question_id, '(3,4,5)', false), (question_id, '(-1,-2,-3)', false), (question_id, '(2,3,4)', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Mặt phẳng', 'Mặt phẳng Oxy có phương trình là:', 'Mọi điểm trên Oxy đều có z = 0.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'z = 0', true), (question_id, 'x = 0', false), (question_id, 'y = 0', false), (question_id, 'x + y = 0', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Khoảng cách', 'Khoảng cách từ O(0,0,0) đến A(1,2,2) là:', 'OA = sqrt(1 + 4 + 4) = 3.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '2', false), (question_id, '3', true), (question_id, '4', false), (question_id, '5', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Tích vô hướng', 'Tích vô hướng của a=(1,0,2) và b=(3,1,1) là:', 'a.b = 1*3 + 0*1 + 2*1 = 5.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '3', false), (question_id, '4', false), (question_id, '5', true), (question_id, '6', false);

  -- =========================================================
  -- VAT LY - DE 1
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (physics_id, 'Đề Lý - Sóng cơ', 'Luyện tập bước sóng, tần số và vận tốc truyền sóng', 30, 5, 'medium')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Sóng cơ', 'Công thức liên hệ giữa vận tốc sóng v, bước sóng λ và tần số f là:', 'v = λf.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'v = λf', true), (question_id, 'v = λ/f', false), (question_id, 'v = f/λ', false), (question_id, 'v = λ + f', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Sóng cơ', 'Sóng có f = 50 Hz, λ = 2 m thì v bằng:', 'v = λf = 2*50 = 100 m/s.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '25 m/s', false), (question_id, '50 m/s', false), (question_id, '100 m/s', true), (question_id, '200 m/s', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Chu kỳ', 'Tần số f = 20 Hz thì chu kỳ T là:', 'T = 1/f = 0,05 s.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '0,05 s', true), (question_id, '0,2 s', false), (question_id, '20 s', false), (question_id, '2 s', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Giao thoa sóng', 'Hiện tượng hai sóng gặp nhau tạo vùng cực đại, cực tiểu gọi là:', 'Đó là giao thoa sóng.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Khúc xạ', false), (question_id, 'Giao thoa', true), (question_id, 'Tán sắc', false), (question_id, 'Phản xạ', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Sóng âm', 'Âm nghe được thường có tần số trong khoảng:', 'Tai người nghe được khoảng 20 Hz đến 20000 Hz.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '20 Hz đến 20000 Hz', true), (question_id, '0 Hz đến 10 Hz', false), (question_id, 'Trên 1 MHz', false), (question_id, 'Chỉ 1000 Hz', false);

  -- =========================================================
  -- VAT LY - DE 2
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (physics_id, 'Đề Lý - Dòng điện xoay chiều', 'Luyện tập mạch điện xoay chiều cơ bản', 30, 5, 'hard')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Dòng điện xoay chiều', 'Giá trị hiệu dụng U liên hệ với giá trị cực đại U0 bởi:', 'U = U0/sqrt(2).')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'U = U0/sqrt(2)', true), (question_id, 'U = U0*2', false), (question_id, 'U = U0/2', false), (question_id, 'U = sqrt(2)*U0', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Điện trở', 'Trong mạch chỉ có điện trở R, dòng điện và điện áp:', 'Cùng pha nhau.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Cùng pha', true), (question_id, 'Ngược pha', false), (question_id, 'Lệch pha π/2', false), (question_id, 'Không liên hệ', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Cảm kháng', 'Cảm kháng có công thức:', 'ZL = ωL.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'ZL = ωL', true), (question_id, 'ZL = 1/(ωL)', false), (question_id, 'ZL = R/L', false), (question_id, 'ZL = L/ω', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Dung kháng', 'Dung kháng có công thức:', 'ZC = 1/(ωC).')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'ZC = 1/(ωC)', true), (question_id, 'ZC = ωC', false), (question_id, 'ZC = C/ω', false), (question_id, 'ZC = R*C', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Cộng hưởng', 'Điều kiện cộng hưởng trong mạch RLC nối tiếp là:', 'ZL = ZC.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'ZL = ZC', true), (question_id, 'R = 0', false), (question_id, 'ZL = R', false), (question_id, 'ZC = R', false);

  -- =========================================================
  -- VAT LY - DE 3
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (physics_id, 'Đề Lý - Quang học', 'Luyện tập thấu kính, phản xạ và khúc xạ ánh sáng', 30, 5, 'medium')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Khúc xạ ánh sáng', 'Hiện tượng tia sáng đổi hướng khi truyền qua mặt phân cách hai môi trường gọi là:', 'Đó là khúc xạ ánh sáng.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Khúc xạ', true), (question_id, 'Nhiễu xạ', false), (question_id, 'Giao thoa', false), (question_id, 'Tán sắc', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Phản xạ ánh sáng', 'Góc phản xạ so với góc tới thì:', 'Theo định luật phản xạ: góc phản xạ bằng góc tới.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Bằng góc tới', true), (question_id, 'Lớn gấp đôi', false), (question_id, 'Nhỏ hơn một nửa', false), (question_id, 'Luôn bằng 0', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Thấu kính', 'Thấu kính hội tụ có tiêu cự:', 'Thấu kính hội tụ có tiêu cự dương theo quy ước phổ thông.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Dương', true), (question_id, 'Âm', false), (question_id, 'Bằng 0', false), (question_id, 'Không xác định', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Công thức thấu kính', 'Công thức thấu kính mỏng là:', '1/f = 1/d + 1/d''.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, '1/f = 1/d + 1/d''', true), (question_id, 'f = d + d''', false), (question_id, '1/f = d + d''', false), (question_id, 'f = 1/d - 1/d''', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Tán sắc', 'Hiện tượng ánh sáng trắng bị phân tích thành nhiều màu gọi là:', 'Đó là tán sắc ánh sáng.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Tán sắc', true), (question_id, 'Phản xạ', false), (question_id, 'Khúc xạ đơn thuần', false), (question_id, 'Truyền thẳng', false);

  -- =========================================================
  -- VAT LY - DE 4
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (physics_id, 'Đề Lý - Hạt nhân nguyên tử', 'Luyện tập phóng xạ, chu kỳ bán rã và năng lượng hạt nhân', 30, 5, 'hard')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Phóng xạ', 'Phóng xạ là hiện tượng:', 'Hạt nhân không bền tự phát biến đổi và phát ra tia phóng xạ.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Hạt nhân tự phát biến đổi', true), (question_id, 'Electron đổi quỹ đạo', false), (question_id, 'Vật nóng phát sáng', false), (question_id, 'Dòng điện trong kim loại', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Chu kỳ bán rã', 'Sau một chu kỳ bán rã, số hạt nhân còn lại là:', 'Còn một nửa số hạt ban đầu.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Một nửa', true), (question_id, 'Toàn bộ', false), (question_id, 'Gấp đôi', false), (question_id, 'Bằng 0', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Tia alpha', 'Tia alpha là dòng hạt:', 'Tia alpha là hạt nhân heli.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Hạt nhân heli', true), (question_id, 'Electron', false), (question_id, 'Photon', false), (question_id, 'Neutron đơn lẻ', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Năng lượng hạt nhân', 'Công thức Einstein liên hệ khối lượng và năng lượng là:', 'E = mc^2.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'E = mc^2', true), (question_id, 'E = mgh', false), (question_id, 'E = Pt', false), (question_id, 'E = qU', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Phản ứng hạt nhân', 'Trong phản ứng hạt nhân, đại lượng nào được bảo toàn?', 'Điện tích và số khối được bảo toàn.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Điện tích và số khối', true), (question_id, 'Khối lượng nghỉ tuyệt đối', false), (question_id, 'Nhiệt độ', false), (question_id, 'Thể tích', false);

  -- =========================================================
  -- HOA HOC - DE 1
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (chemistry_id, 'Đề Hóa - Kim loại kiềm', 'Luyện tập tính chất kim loại kiềm và hợp chất', 30, 5, 'medium')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Kim loại kiềm', 'Kim loại kiềm thuộc nhóm nào trong bảng tuần hoàn?', 'Kim loại kiềm thuộc nhóm IA.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'IA', true), (question_id, 'IIA', false), (question_id, 'VIIA', false), (question_id, 'VIIIA', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Natri', 'Ký hiệu hóa học của natri là:', 'Natri có ký hiệu Na.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Na', true), (question_id, 'N', false), (question_id, 'Ni', false), (question_id, 'Ca', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Kim loại kiềm', 'Kim loại kiềm phản ứng với nước tạo ra:', 'Tạo bazơ kiềm và khí hidro.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Bazơ và H2', true), (question_id, 'Axit và O2', false), (question_id, 'Muối và Cl2', false), (question_id, 'Không phản ứng', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Hợp chất natri', 'NaOH là:', 'NaOH là natri hiđroxit, một bazơ mạnh.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Bazơ mạnh', true), (question_id, 'Axit mạnh', false), (question_id, 'Muối trung hòa', false), (question_id, 'Oxit axit', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Kim loại kiềm', 'Tính chất đặc trưng của kim loại kiềm là:', 'Kim loại kiềm có tính khử mạnh.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Tính khử mạnh', true), (question_id, 'Tính oxi hóa mạnh', false), (question_id, 'Trơ hóa học', false), (question_id, 'Không dẫn điện', false);

  -- =========================================================
  -- HOA HOC - DE 2
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (chemistry_id, 'Đề Hóa - Hidrocacbon', 'Luyện tập ankan, anken, ankadien và aren', 30, 5, 'medium')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Ankan', 'Công thức chung của ankan là:', 'Ankan có công thức CnH2n+2.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'CnH2n+2', true), (question_id, 'CnH2n', false), (question_id, 'CnH2n-2', false), (question_id, 'CnH2nO2', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Anken', 'Anken có liên kết đặc trưng là:', 'Anken chứa một liên kết đôi C=C.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Liên kết đôi C=C', true), (question_id, 'Liên kết ba C≡C', false), (question_id, 'Liên kết ion', false), (question_id, 'Liên kết kim loại', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Benzen', 'Công thức phân tử của benzen là:', 'Benzen có công thức C6H6.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'C6H6', true), (question_id, 'C6H12', false), (question_id, 'C2H2', false), (question_id, 'CH4', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Phản ứng cộng', 'Anken dễ tham gia phản ứng nào?', 'Do có liên kết đôi, anken dễ tham gia phản ứng cộng.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Phản ứng cộng', true), (question_id, 'Phản ứng trung hòa', false), (question_id, 'Phản ứng thủy phân este', false), (question_id, 'Phản ứng xà phòng hóa', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Metan', 'Metan có công thức là:', 'Metan là CH4.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'CH4', true), (question_id, 'C2H4', false), (question_id, 'C2H2', false), (question_id, 'C6H6', false);

  -- =========================================================
  -- HOA HOC - DE 3
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (chemistry_id, 'Đề Hóa - Axit, bazơ và muối', 'Luyện tập phân loại và phản ứng axit bazơ', 30, 5, 'easy')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Axit', 'HCl là:', 'HCl là axit clohiđric.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Axit', true), (question_id, 'Bazơ', false), (question_id, 'Muối', false), (question_id, 'Oxit bazơ', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Bazơ', 'NaOH là:', 'NaOH là bazơ mạnh.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Bazơ', true), (question_id, 'Axit', false), (question_id, 'Muối', false), (question_id, 'Este', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Muối', 'NaCl là:', 'NaCl là muối natri clorua.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Muối', true), (question_id, 'Axit', false), (question_id, 'Bazơ', false), (question_id, 'Ancol', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Trung hòa', 'Axit tác dụng với bazơ tạo thành:', 'Phản ứng trung hòa tạo muối và nước.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Muối và nước', true), (question_id, 'Kim loại và nước', false), (question_id, 'Axit mới', false), (question_id, 'Khí oxi', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'pH', 'Dung dịch có pH < 7 thường là:', 'pH < 7 là môi trường axit.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Axit', true), (question_id, 'Bazơ', false), (question_id, 'Trung tính', false), (question_id, 'Muối khan', false);

  -- =========================================================
  -- HOA HOC - DE 4
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (chemistry_id, 'Đề Hóa - Polime', 'Luyện tập khái niệm polime và vật liệu polime', 30, 5, 'medium')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Polime', 'Polime là hợp chất có phân tử khối:', 'Polime có phân tử khối rất lớn do nhiều mắt xích tạo thành.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Rất lớn', true), (question_id, 'Rất nhỏ', false), (question_id, 'Luôn bằng 18', false), (question_id, 'Luôn bằng 44', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Polietilen', 'Polietilen được tạo từ monome nào?', 'Polietilen được trùng hợp từ etilen.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Etilen', true), (question_id, 'Metan', false), (question_id, 'Benzen', false), (question_id, 'Etanol', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Tơ nilon', 'Tơ nilon thuộc loại:', 'Tơ nilon là tơ tổng hợp.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Tơ tổng hợp', true), (question_id, 'Tơ thiên nhiên', false), (question_id, 'Kim loại', false), (question_id, 'Gốm', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Cao su', 'Cao su thiên nhiên có tính chất nổi bật là:', 'Cao su có tính đàn hồi.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Đàn hồi', true), (question_id, 'Giòn', false), (question_id, 'Dẫn điện mạnh', false), (question_id, 'Tan tốt trong nước', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Chất dẻo', 'PVC là tên viết tắt của:', 'PVC là poli(vinyl clorua).')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'Poli(vinyl clorua)', true), (question_id, 'Polietilen', false), (question_id, 'Polistiren', false), (question_id, 'Cao su buna', false);

  -- =========================================================
  -- TIENG ANH - DE 1
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (english_id, 'Đề Anh - Tenses', 'Practice basic English tenses', 30, 5, 'easy')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Present Simple', 'He _____ to school every day.', 'With he/she/it in present simple, use goes.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'goes', true), (question_id, 'go', false), (question_id, 'going', false), (question_id, 'went', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Past Simple', 'They _____ football yesterday.', 'Yesterday indicates past simple.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'played', true), (question_id, 'play', false), (question_id, 'plays', false), (question_id, 'playing', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Present Perfect', 'I _____ this movie before.', 'Use present perfect: have seen.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'have seen', true), (question_id, 'saw', false), (question_id, 'see', false), (question_id, 'am seeing', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Future Simple', 'She _____ visit Da Nang next week.', 'Future simple uses will + verb.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'will', true), (question_id, 'did', false), (question_id, 'has', false), (question_id, 'was', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Present Continuous', 'Look! The baby _____ crying.', 'Use is + V-ing.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'is', true), (question_id, 'are', false), (question_id, 'am', false), (question_id, 'be', false);

  -- =========================================================
  -- TIENG ANH - DE 2
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (english_id, 'Đề Anh - Conditional Sentences', 'Practice conditional sentences type 1 and 2', 30, 5, 'medium')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Conditional Type 1', 'If it rains, we _____ at home.', 'Type 1: If + present simple, will + V.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'will stay', true), (question_id, 'stayed', false), (question_id, 'stay', false), (question_id, 'would stay', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Conditional Type 2', 'If I were you, I _____ harder.', 'Type 2 uses would + V.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'would study', true), (question_id, 'will study', false), (question_id, 'study', false), (question_id, 'studied', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Conditional Type 1', 'If she studies hard, she _____ the exam.', 'Likely future result uses will pass.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'will pass', true), (question_id, 'passed', false), (question_id, 'would pass', false), (question_id, 'passing', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Conditional Type 2', 'If he had more time, he _____ more books.', 'Hypothetical present uses would read.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'would read', true), (question_id, 'will read', false), (question_id, 'reads', false), (question_id, 'readed', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Conditional Type 1', 'If you heat water to 100°C, it _____.', 'A general truth: boils.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'boils', true), (question_id, 'boiled', false), (question_id, 'would boil', false), (question_id, 'boiling', false);

  -- =========================================================
  -- TIENG ANH - DE 3
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (english_id, 'Đề Anh - Relative Clauses', 'Practice who, which, that, where', 30, 5, 'medium')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Relative Pronouns', 'The man _____ lives next door is a doctor.', 'Use who for people as subject.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'who', true), (question_id, 'which', false), (question_id, 'where', false), (question_id, 'when', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Relative Pronouns', 'This is the book _____ I bought yesterday.', 'Use which/that for things.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'which', true), (question_id, 'who', false), (question_id, 'where', false), (question_id, 'whose', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Relative Adverbs', 'That is the school _____ I studied.', 'Use where for place.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'where', true), (question_id, 'who', false), (question_id, 'which', false), (question_id, 'when', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Relative Pronouns', 'The girl _____ bike was stolen is sad.', 'Use whose for possession.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'whose', true), (question_id, 'who', false), (question_id, 'which', false), (question_id, 'where', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Relative Clauses', 'I remember the day _____ we first met.', 'Use when for time.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'when', true), (question_id, 'where', false), (question_id, 'who', false), (question_id, 'which', false);

  -- =========================================================
  -- TIENG ANH - DE 4
  -- =========================================================
  INSERT INTO exams (subject_id, title, description, duration_minutes, total_questions, difficulty)
  VALUES (english_id, 'Đề Anh - Vocabulary', 'Practice common English vocabulary', 30, 5, 'easy')
  RETURNING id INTO exam_id;

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Synonyms', 'Choose the synonym of "quick".', 'Fast means quick.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'fast', true), (question_id, 'slow', false), (question_id, 'late', false), (question_id, 'weak', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Antonyms', 'Choose the antonym of "hot".', 'Cold is the opposite of hot.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'cold', true), (question_id, 'warm', false), (question_id, 'heat', false), (question_id, 'fire', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Nouns', 'A person who teaches students is a:', 'A teacher teaches students.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'teacher', true), (question_id, 'driver', false), (question_id, 'farmer', false), (question_id, 'doctor', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Adjectives', 'Choose the adjective: "beautiful".', 'Beautiful is an adjective.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'beautiful', true), (question_id, 'beauty', false), (question_id, 'beautifully', false), (question_id, 'beautify', false);

  INSERT INTO questions (exam_id, topic, content, explanation)
  VALUES (exam_id, 'Verbs', 'Choose the verb in this list.', 'Run is a verb.')
  RETURNING id INTO question_id;
  INSERT INTO answers (question_id, content, is_correct) VALUES
  (question_id, 'run', true), (question_id, 'happy', false), (question_id, 'table', false), (question_id, 'blue', false);

END $$;
