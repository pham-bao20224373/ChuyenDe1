# 🚀 HƯỚNG DẪN CHẠY DỰ ÁN - Luyện Thi Cấp 3

## 📁 CẤU TRÚC PROJECT

```
app_cd2/
├── 📂 database/
│   └── app_cd2.sql              ← SQL tạo bảng + dữ liệu mẫu
│
├── 📂 backend/                  ← Copy vào xampp/htdocs/app_cd2/api/
│   ├── index.php                ← Router API
│   ├── .htaccess                ← Apache URL rewrite
│   ├── config/
│   │   └── database.php         ← Cấu hình kết nối MySQL
│   ├── helpers/
│   │   ├── response.php         ← Helper trả JSON
│   │   └── auth.php             ← Helper token
│   └── controllers/
│       ├── AuthController.php   ← Đăng ký, đăng nhập
│       ├── SubjectController.php← Môn học
│       ├── ExamController.php   ← Đề thi
│       ├── QuestionController.php← Câu hỏi
│       └── ResultController.php ← Nộp bài, lịch sử, phân tích
│
└── 📂 flutter_app/              ← Dự án Flutter
    ├── pubspec.yaml
    └── lib/
        ├── main.dart
        ├── services/
        │   └── api_service.dart
        ├── models/
        │   └── models.dart
        ├── providers/
        │   ├── auth_provider.dart
        │   └── exam_provider.dart
        └── screens/
            ├── splash_screen.dart
            ├── home_screen.dart
            ├── exam_list_screen.dart
            ├── exam_screen.dart
            ├── result_screen.dart
            ├── history_screen.dart
            ├── profile_screen.dart
            └── auth/
                ├── login_screen.dart
                └── register_screen.dart
```

---

## 🗄️ BƯỚC 1: TẠO DATABASE

### 1.1 Mở XAMPP Control Panel
- Start **Apache** và **MySQL**

### 1.2 Import SQL
1. Mở trình duyệt → `http://localhost/phpmyadmin`
2. Click **"New"** (Tạo database mới)
3. Nhập tên: `app_cd2` → Chọn charset `utf8mb4_unicode_ci` → **Create**
4. Chọn database `app_cd2` → Click tab **"Import"**
5. Chọn file `database/app_cd2.sql` → Click **"Go"**

✅ Kết quả: 7 bảng được tạo với dữ liệu mẫu

---

## 🌐 BƯỚC 2: CÀI ĐẶT BACKEND PHP

### 2.1 Sao chép thư mục
```
Sao chép thư mục "backend" vào:
Windows: C:\xampp\htdocs\app_cd2\api\
macOS:   /Applications/XAMPP/htdocs/app_cd2/api/
Linux:   /opt/lampp/htdocs/app_cd2/api/
```

### 2.2 Cấu trúc trong htdocs
```
htdocs/
└── app_cd2/
    └── api/
        ├── index.php
        ├── .htaccess
        ├── config/
        ├── helpers/
        └── controllers/
```

### 2.3 Kiểm tra Apache có bật mod_rewrite
- Trong XAMPP → Click **Config** của Apache → `httpd.conf`
- Tìm dòng `#LoadModule rewrite_module` → Bỏ dấu `#`
- Restart Apache

### 2.4 Kiểm tra API hoạt động
Mở trình duyệt, truy cập:
```
http://localhost/app_cd2/api/subjects
```
Kết quả mong đợi:
```json
{
  "success": true,
  "message": "Danh sách môn học",
  "data": [...]
}
```

---

## 📱 BƯỚC 3: CÀI ĐẶT FLUTTER APP

### 3.1 Yêu cầu
- Flutter SDK 3.1.0 trở lên
- Android Studio / VS Code
- Android Emulator hoặc điện thoại thật

### 3.2 Cài đặt dependencies
```bash
cd flutter_app
flutter pub get
```

### 3.3 ⚠️ QUAN TRỌNG: Cấu hình địa chỉ IP

Mở file `lib/services/api_service.dart`, tìm dòng:
```dart
static const String baseUrl = 'http://10.0.2.2/app_cd2/api';
```

Thay đổi theo môi trường:

| Môi trường | Địa chỉ |
|------------|---------|
| Android Emulator | `http://10.0.2.2/app_cd2/api` ✅ (mặc định) |
| iOS Simulator | `http://localhost/app_cd2/api` |
| Điện thoại thật | `http://192.168.x.x/app_cd2/api` (IP máy tính trong LAN) |

> **Tìm IP máy tính:**
> - Windows: `ipconfig` trong CMD
> - macOS/Linux: `ifconfig` hoặc `ip addr`

### 3.4 Chạy ứng dụng
```bash
# Kiểm tra thiết bị
flutter devices

# Chạy app
flutter run

# Hoặc build APK
flutter build apk --debug
```

### 3.5 Cấu hình Android (quan trọng)
Thêm vào file `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Nếu dùng `http://` (không phải `https://`), thêm trong thẻ `<application>`:
```xml
android:usesCleartextTraffic="true"
```

---

## 🧪 BƯỚC 4: KIỂM TRA

### Test API bằng Postman/curl

**Đăng nhập:**
```bash
curl -X POST http://localhost/app_cd2/api/login \
  -H "Content-Type: application/json" \
  -d '{"email":"an@example.com","password":"123456"}'
```

**Lấy môn học:**
```bash
curl http://localhost/app_cd2/api/subjects
```

**Lấy đề thi:**
```bash
curl http://localhost/app_cd2/api/exams?subject_id=1
```

**Lấy câu hỏi:**
```bash
curl http://localhost/app_cd2/api/questions?exam_id=1
```

### Tài khoản mẫu
| Email | Mật khẩu |
|-------|----------|
| an@example.com | 123456 |
| binh@example.com | 123456 |

---

## 🔑 DANH SÁCH API

| Method | Endpoint | Mô tả |
|--------|----------|-------|
| POST | `/register` | Đăng ký tài khoản |
| POST | `/login` | Đăng nhập |
| GET | `/profile?user_id=` | Thông tin user |
| GET | `/subjects` | Danh sách môn học |
| GET | `/exams?subject_id=` | Danh sách đề thi |
| GET | `/questions?exam_id=` | Câu hỏi + đáp án |
| POST | `/submit_exam` | Nộp bài thi |
| GET | `/history?user_id=` | Lịch sử thi |
| GET | `/analysis?user_id=` | Phân tích kiến thức |

---

## ❗ XỬ LÝ LỖI THƯỜNG GẶP

### Lỗi kết nối mạng (Flutter)
```
SocketException: Failed host lookup
```
→ Kiểm tra lại địa chỉ IP trong `api_service.dart`
→ Đảm bảo XAMPP đang chạy
→ Thêm `android:usesCleartextTraffic="true"` vào AndroidManifest.xml

### Lỗi 404 (Backend)
```
{"success":false,"message":"Endpoint không tồn tại"}
```
→ Kiểm tra file `.htaccess` đã đặt đúng vị trí
→ Kiểm tra Apache đã bật `mod_rewrite`

### Lỗi kết nối database
```
Lỗi kết nối database
```
→ Kiểm tra MySQL đang chạy trong XAMPP
→ Kiểm tra tên database trong `config/database.php` là `app_cd2`
→ Đảm bảo đã import file SQL thành công

### Lỗi tiếng Việt bị lỗi ký tự
→ Đảm bảo database dùng charset `utf8mb4_unicode_ci`
→ File PHP đã `$db->set_charset('utf8mb4')`
→ Header PHP có `charset=UTF-8`

---

## 📊 DỮ LIỆU MẪU ĐÃ CÓ

- **2 tài khoản**: an@example.com, binh@example.com (mật khẩu: 123456)
- **4 môn học**: Toán, Lý, Hóa, Anh
- **8 đề thi**: 2 đề/môn
- **20 câu hỏi**: 5 câu/đề (4 đáp án mỗi câu)
- Đầy đủ **topic** cho từng câu để phân tích kiến thức yếu

---

> 💡 **Tip:** Để thêm câu hỏi mới, truy cập phpMyAdmin và thêm vào bảng `questions` và `answers`. Đừng quên cập nhật `total_questions` trong bảng `exams`.
