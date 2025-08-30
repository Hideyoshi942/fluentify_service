package com.hideyoshi.identity.entity.user;

import com.hideyoshi.identity.entity.auth.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToMany;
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
import java.util.Set;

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
    String proficiencyLevel;  // Trình độ hiện tại (Beginner, Intermediate, Advanced)

    @Column(name = "learningGoal")
    String learningGoal;  // Mục tiêu học tập (vd: Giao tiếp cơ bản, Thi lấy chứng chỉ)

    @Column(name = "totalLearningHours")
    double totalLearningHours;  // Tổng số giờ học tích lũy

    @Column(name = "lastActiveTime")
    LocalDateTime lastActiveTime;  // Thời điểm người dùng hoạt động gần nhất

    @Column(name = "aiProgressScore")
    Double aiProgressScore;  // Điểm đánh giá tiến bộ từ hệ thống AI (thang điểm tuỳ chỉnh)

    @Column(name = "preferredPlatform")
    String preferredPlatform;  // Nền tảng học ưa thích (Mobile, Web, Tablet...)

    @Column(name = "accountStatus")
    String accountStatus;  // Trạng thái tài khoản (Active, Inactive, Banned...)

    @Column(name = "learningStreak")
    Integer learningStreak;  // Số ngày học liên tiếp

    @Column(name = "longestStreak")
    private Integer longestStreak;

    @Column(name = "lastStudyDate")
    private LocalDate lastStudyDate;

    @Column(name = "createdAt")
    LocalDateTime createdAt;  // Ngày tạo hồ sơ

    @Column(name = "updatedAt")
    LocalDateTime updatedAt;  // Ngày cập nhật hồ sơ gần nhất

    @JoinColumn(name = "userId")
    @OneToOne
    User userId;  // ID người dùng bên hệ thống User Identity (MySQL)

    @JoinColumn(name = "friends")
    @OneToMany
    Set<UserProfile> friends;  // Danh sách bạn bè hoặc kết nối học tập

    @JoinColumn(name = "aiReports")
    @OneToMany
    Set<AIReport> aiReports;  // Danh sách báo cáo, đánh giá từ AI dành cho người dùng
}
