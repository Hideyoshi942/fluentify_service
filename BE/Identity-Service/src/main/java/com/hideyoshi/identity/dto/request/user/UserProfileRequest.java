package com.hideyoshi.identity.dto.request.user;

import com.hideyoshi.identity.entity.auth.User;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.experimental.FieldDefaults;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class UserProfileRequest {
    String email;

    String username;  // Họ và tên đầy đủ của người dùng

    String gender;  // Giới tính (Male, Female, Other)

    LocalDate birthday;  // Ngày sinh

    String country;  // Quốc gia người dùng đang sinh sống

    String nativeLanguage;  // Ngôn ngữ mẹ đẻ của người dùng (vd: "vi", "en", "ja")

    String targetLanguage;  // Ngôn ngữ đang học (vd: "en", "ja", "ko")

    String proficiencyLevel;  // Trình độ hiện tại (Beginner, Intermediate, Advanced)

    String learningGoal;  // Mục tiêu học tập (vd: Giao tiếp cơ bản, Thi lấy chứng chỉ)

    String accountStatus;  // Trạng thái tài khoản (Active, Inactive, Banned...)

    Integer learningStreak;  // Số ngày học liên tiếp

    LocalDateTime createdAt = LocalDateTime.now();  // Ngày tạo hồ sơ

    User userId;  // ID người dùng bên hệ thống User Identity (MySQL)
}
