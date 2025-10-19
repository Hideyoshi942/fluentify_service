Language Learning Backend API
🚀 Tổng Quan
fluentify_service là hệ thống backend cung cấp API cho nền tảng học ngoại ngữ thông minh, hỗ trợ người học luyện tập ngôn ngữ theo thời gian thực, tích hợp AI Teacher, quản lý tài khoản, và phân quyền bảo mật.

Hệ thống được xây dựng với kiến trúc hiện đại:

✅ Spring Boot 3.x
✅ Java 17+
✅ JWT Authentication
✅ Spring Security
✅ RESTful API
✅ MapStruct cho chuyển đổi DTO
✅ Chuẩn hoá tầng Service - DTO - Entity

🏗️ Kiến Trúc Tổng Thể
rust

Client (Web/App)  <-->  fluentify_service (REST API)  <-->  Database
|
AI Teacher API / External NLP
🛠️ Công Nghệ Sử Dụng
Thành phần	Công nghệ
Ngôn ngữ lập trình	Java 17+
Framework chính	Spring Boot 3.x
Xác thực & phân quyền	Spring Security + JWT
Quản lý project	Maven
Chuyển đổi dữ liệu	MapStruct
Database (tuỳ chỉnh)	PostgreSQL / MySQL
API tiêu chuẩn	RESTful, JSON Response

📝 Tính Năng Chính
Đăng ký / Đăng nhập tài khoản

Quản lý người dùng, thông tin hồ sơ

Phân quyền dựa trên Role (USER, ADMIN)

Xác thực JWT bảo mật

API phục vụ dịch vụ học ngoại ngữ (mở rộng sau)

Tương thích dễ dàng với Web/App client

Chuẩn hoá tầng DTO - Entity - Mapper

▶️ Hướng Dẫn Chạy Dự Án
Yêu cầu:
JDK 17+
Maven 3.8+
Database PostgreSQL hoặc MySQL

Cài đặt & chạy:

bash
git clone https://github.com/Hideyoshi942/fluentify_service
cd fluentify_service
mvn clean install
mvn spring-boot:run
Mặc định ứng dụng chạy trên:

http://localhost:8888
🔐 Tài Khoản Mặc Định (tùy chỉnh theo project)
Username	Password	Quyền hạn
admin	admin	ADMIN
user	user	USER

📌 Một Số API Tham Khảo
Phương thức	Endpoint	Mô tả
POST	/users/registration	Đăng ký tài khoản
POST	/users/login	Đăng nhập nhận token
GET	/users/me	Thông tin cá nhân
GET	/admin/users	Danh sách user (ADMIN)

Lưu ý: Hầu hết các API cần gửi Header:

http
Authorization: Bearer <token>
🌟 Định Hướng Phát Triển
Tích hợp AI Teacher giao tiếp qua Text/Voice

Thêm hệ thống thống kê tiến độ học tập

Bổ sung tính năng luyện nói thời gian thực

Chuẩn hoá CI/CD pipeline

Viết Unit Test, Integration Test

🤝 Đóng Góp
Hoan nghênh mọi ý tưởng, đóng góp, hoặc phản hồi từ cộng đồng. Hãy tạo Pull Request hoặc Issue trên GitHub.

📃 Giấy Phép
Dự án phát triển nội bộ, hoặc theo giấy phép MIT (có thể điều chỉnh).

🔧 Liên Hệ
Author: Hide Yoshi

Email: kietchu927@gmail.com

Github: https://github.com/Hideyoshi942