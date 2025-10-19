package com.hideyoshi.course.constant;

/**
 * Enum định nghĩa các loại bài tập (ExerciseType) được sử dụng trong hệ thống học ngoại ngữ với AI.
 * Mỗi loại bài tập đại diện cho một kiểu tương tác học khác nhau, có thể áp dụng cho các kỹ năng như: từ vựng, ngữ pháp, nghe, nói, viết, dịch,...
 */
public enum ExerciseType {
    /** Trộn nhiều dạng câu hỏi trong một bài (trắc nghiệm + điền từ + reorder...) */
    MIXED,
    /** Bài kiểm tra nhanh theo dạng trắc nghiệm/multiple choice/true-false */
    QUIZ,
    /** Bài viết: người học gõ đoạn văn, chấm thủ công/AI */
    WRITING,
    /** Bài dịch: dịch Anh↔Việt/ Nhật..., có thể chấm AI */
    TRANSLATION,
    /** Điền vào chỗ trống */
    FILL_IN_BLANK,
    /** Sắp xếp câu/ cụm từ tạo thành câu đúng */
    SENTENCE_REORDER,
    /** Một đáp án đúng */
    SINGLE_CHOICE,
    /** Nhiều đáp án đúng */
    MULTI_CHOICE,
    /** Đúng / Sai */
    TRUE_FALSE,
    /** Nghe → trả lời (có thể kèm file audio) */
    LISTENING,
    /** Nói → ghi âm / chấm phát âm */
    SPEAKING
}
