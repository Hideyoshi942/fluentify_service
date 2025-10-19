package com.hideyoshi.identity.entity.user;

import com.hideyoshi.identity.constant.ProficiencyLevel;
import com.hideyoshi.identity.entity.auth.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToOne;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
@Entity
public class UserProfile {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    String id;

    @Column(name = "email")
    String email;

    @Column(name = "username")
    String username;  // Họ và tên đầy đủ của người dùng

    @Column(name = "avatarUrl")
    String avatarUrl;  // Đường dẫn ảnh đại diện người dùng

    @Column(name = "gender")
    String gender;  // Giới tính (Male, Female, Other)

    @Column(name = "birthday")
    LocalDate birthday;  // Ngày sinh

    @Column(name = "country")
    String country;  // Quốc gia người dùng đang sinh sống

    @Column(name = "nativeLanguage")
    String nativeLanguage;  // Ngôn ngữ mẹ đẻ của người dùng (vd: "vi", "en", "ja")

    @Column(name = "targetLanguage")
    String targetLanguage;  // Ngôn ngữ đang học (vd: "en", "ja", "ko")

    @Column(name = "proficiencyLevel")
    @Enumerated(EnumType.STRING)
    @Builder.Default
    ProficiencyLevel proficiencyLevel = ProficiencyLevel.BEGINNER;  // Trình độ hiện tại (Beginner, Intermediate, Advanced)

    @Column(name = "learningGoal")
    String learningGoal;  // Mục tiêu học tập (vd: Giao tiếp cơ bản, Thi lấy chứng chỉ)

    @Column(name = "lastActiveTime")
    LocalDateTime lastActiveTime;  // Thời điểm người dùng hoạt động gần nhất

    @Column(name = "aiProgressScore")
    Double aiProgressScore;  // Điểm đánh giá tiến bộ từ hệ thống AI (thang điểm tuỳ chỉnh)

    @Column(name = "accountStatus")
    String accountStatus;  // Trạng thái tài khoản (Active, Inactive, Banned...)

    @Column(name = "learningStreak")
    Integer learningStreak;  // Số ngày học liên tiếp

    @Column(name = "longestStreak")
    Integer longestStreak;

    @Column(name = "lastStudyDate")
    LocalDate lastStudyDate;

    boolean firstPlacementDone;

    @Column(name = "createdAt")
    LocalDateTime createdAt;  // Ngày tạo hồ sơ

    @Column(name = "updatedAt")
    LocalDateTime updatedAt;  // Ngày cập nhật hồ sơ gần nhất

    @JoinColumn(name = "userId")
    @OneToOne
    User userId;  // ID người dùng bên hệ thống User Identity (MySQL)
}
