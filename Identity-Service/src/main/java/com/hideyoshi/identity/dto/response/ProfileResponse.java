package com.hideyoshi.identity.dto.response;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Past;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.experimental.FieldDefaults;

import java.time.LocalDate;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class ProfileResponse {
    String id;

    @NotBlank(message = "Email is required")
    String email;

    @NotBlank(message = "Full name is required")
    String userName;  // Họ và tên đầy đủ

    String avatarUrl;  // URL ảnh đại diện (không bắt buộc)

    String gender;  // Giới tính (Male, Female, Other)

    @Past(message = "Birthday must be in the past")
    LocalDate birthday;  // Ngày sinh

    String country;  // Quốc gia

    @NotBlank(message = "Native language is required")
    String nativeLanguage;  // Ngôn ngữ mẹ đẻ

    @NotBlank(message = "Target language is required")
    String targetLanguage;  // Ngôn ngữ đang học

    String proficiencyLevel;  // Trình độ (Beginner, Intermediate, Advanced)

    String learningGoal;  // Mục tiêu học

    String preferredPlatform;  // Nền tảng học ưa thích (Mobile, Web,...)

    @NotBlank(message = "UserId is required")
    String userId;  // Liên kết với tài khoản hệ thống (MySQL)
}
