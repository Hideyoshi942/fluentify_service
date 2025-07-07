package com.hideyoshi.profile.entity;

import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.FieldDefaults;
import org.springframework.data.neo4j.core.schema.GeneratedValue;
import org.springframework.data.neo4j.core.schema.Id;
import org.springframework.data.neo4j.core.schema.Node;
import org.springframework.data.neo4j.core.schema.Property;
import org.springframework.data.neo4j.core.schema.Relationship;
import org.springframework.data.neo4j.core.support.UUIDStringGenerator;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Set;

@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
@Node("UserProfile")
public class UserProfile {
    @Id
    @GeneratedValue(generatorClass = UUIDStringGenerator.class)
    String id;  // ID Neo4j, UUID dạng String, định danh duy nhất cho UserProfile

    @Property("email")
    String email;

    @Property("username")
    String username;  // Họ và tên đầy đủ của người dùng

    @Property("avatarUrl")
    String avatarUrl;  // Đường dẫn ảnh đại diện người dùng

    @Property("gender")
    String gender;  // Giới tính (Male, Female, Other)

    @Property("birthday")
    LocalDate birthday;  // Ngày sinh

    @Property("country")
    String country;  // Quốc gia người dùng đang sinh sống

    @Property("nativeLanguage")
    String nativeLanguage;  // Ngôn ngữ mẹ đẻ của người dùng (vd: "vi", "en", "ja")

    @Property("targetLanguage")
    String targetLanguage;  // Ngôn ngữ đang học (vd: "en", "ja", "ko")

    @Property("proficiencyLevel")
    String proficiencyLevel;  // Trình độ hiện tại (Beginner, Intermediate, Advanced)

    @Property("learningGoal")
    String learningGoal;  // Mục tiêu học tập (vd: Giao tiếp cơ bản, Thi lấy chứng chỉ)

    @Property("totalLearningHours")
    double totalLearningHours;  // Tổng số giờ học tích lũy

    @Property("lastActiveTime")
    LocalDateTime lastActiveTime;  // Thời điểm người dùng hoạt động gần nhất

    @Property("aiProgressScore")
    Double aiProgressScore;  // Điểm đánh giá tiến bộ từ hệ thống AI (thang điểm tuỳ chỉnh)

    @Property("preferredPlatform")
    String preferredPlatform;  // Nền tảng học ưa thích (Mobile, Web, Tablet...)

    @Property("accountStatus")
    String accountStatus;  // Trạng thái tài khoản (Active, Inactive, Banned...)

    @Property("learningStreak")
    Integer learningStreak;  // Số ngày học liên tiếp

    @Property("createdAt")
    LocalDateTime createdAt;  // Ngày tạo hồ sơ

    @Property("updatedAt")
    LocalDateTime updatedAt;  // Ngày cập nhật hồ sơ gần nhất

    @Property("userId")
    String userId;  // ID người dùng bên hệ thống User Identity (MySQL)

    @Relationship(type = "FRIEND_WITH", direction = Relationship.Direction.OUTGOING)
    Set<UserProfile> friends;  // Danh sách bạn bè hoặc kết nối học tập

    @Relationship(type = "RECEIVES_FEEDBACK", direction = Relationship.Direction.OUTGOING)
    Set<AIReport> aiReports;  // Danh sách báo cáo, đánh giá từ AI dành cho người dùng
}
