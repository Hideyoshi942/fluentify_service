package com.hideyoshi.course.constant;

public enum AttemptStatus {
    IN_PROGRESS,  // Người dùng đang làm bài, chưa nộp
    COMPLETED,    // Người dùng hoàn thành bài, chưa nộp
    SUBMITTED,    // Đã nộp, đang chờ chấm
    GRADED,       // Đã được chấm điểm xong
    CANCELLED     // Hủy giữa chừng, không tính
}
