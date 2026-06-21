# HanGo Backend - AI Learning Assistant + Recommendation + Exam Module

## 1. Yêu cầu môi trường
- Java 17+
- Maven (hoặc dùng Maven Wrapper nếu có)
- MySQL 8.x đang chạy
- Tài khoản Google AI Studio để lấy Gemini API key: https://aistudio.google.com/app/apikey

## 2. Setup database
Tạo database trống trong MySQL (Hibernate sẽ tự tạo bảng nhờ `ddl-auto: update`):

```sql
CREATE DATABASE hango_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

## 3. Cấu hình biến môi trường
Trong VSCode, mở file `.vscode/launch.json` (sẽ tự tạo khi bạn Run lần đầu với extension
"Extension Pack for Java" + "Spring Boot Extension Pack"), thêm vào phần `env`:

```json
{
  "env": {
    "DB_USERNAME": "root",
    "DB_PASSWORD": "mật_khẩu_mysql_của_bạn",
    "JWT_SECRET": "hango-super-secret-key-change-this-in-production-2026",
    "GEMINI_API_KEY": "key_lấy_từ_google_ai_studio"
  }
}
```

Hoặc set trực tiếp trong terminal trước khi chạy:
```bash
export DB_USERNAME=root
export DB_PASSWORD=your_password
export JWT_SECRET=hango-super-secret-key-change-this-in-production-2026
export GEMINI_API_KEY=your_key
mvn spring-boot:run
```

## 4. Chạy ứng dụng
```bash
mvn clean install
mvn spring-boot:run
```
Server chạy tại `http://localhost:8080`.

## 5. Test nhanh bằng curl

### Đăng ký
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"hocsinh@gmail.com","password":"123456","fullName":"Nguyen Van A"}'
```
Response trả về `token` - dùng cho các request tiếp theo.

### Gửi câu hỏi cho AI Assistant (cần lessonId tồn tại trong DB)
```bash
curl -X POST http://localhost:8080/api/ai-assistant/messages \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <token_vừa_lấy>" \
  -d '{"lessonId":1,"message":"Cho mình ví dụ khác về thì hiện tại hoàn thành"}'
```

## 6. Dữ liệu mẫu cần insert thủ công để test
Vì đây là module dành cho learner, dữ liệu Course/Lesson/Question/RecommendationRule
cần được tạo trước (thông thường qua module Admin/Trainer - nằm ngoài phạm vi yêu cầu
hiện tại). Bạn có thể insert trực tiếp bằng SQL hoặc Postman để test:

```sql
INSERT INTO courses (title, description, primary_skill, target_difficulty, status, created_at)
VALUES ('Ngữ pháp: Thì hiện tại hoàn thành', 'Khóa học chuyên sâu về thì hiện tại hoàn thành',
        'GRAMMAR', 'COMPREHENSION', 'PUBLISHED', NOW());

INSERT INTO sections (title, order_index, course_id) VALUES ('Chương 1', 1, 1);

INSERT INTO lessons (title, content_text, order_index, section_id)
VALUES ('Thì hiện tại hoàn thành',
        'Thì hiện tại hoàn thành (Present Perfect) dùng để diễn tả hành động đã xảy ra
        trong quá khứ nhưng còn liên quan đến hiện tại. Công thức: S + have/has + V3/ed...',
        1, 1);

INSERT INTO recommendation_rules (skill_type, threshold_percentage, recommended_course_id, priority, active)
VALUES ('GRAMMAR', 70.0, 1, 1, true);
```

## 7. Lưu ý quan trọng về Gemini API
- `gemini-2.0-flash` và `text-embedding-004` đều có free tier, phù hợp cho giai đoạn dev/test.
- Ngưỡng `hango.ai-assistant.scope-similarity-threshold` trong `application.yml` (mặc định 0.55)
  CẦN được tinh chỉnh dựa trên thử nghiệm thực tế với nội dung bài học tiếng Anh thật của bạn.
  Thử nhiều câu hỏi trong/ngoài phạm vi, log giá trị `similarity` (đã có sẵn log debug trong
  `ScopeGuardrailService`), rồi chốt ngưỡng phù hợp.