package com.hideyoshi.course.constant;

/** Loại câu hỏi — để renderer biết cách hiển thị/chấm */
public enum QuestionType {
    /** Một đáp án đúng */
    SINGLE_CHOICE,
    /** Nhiều đáp án đúng */
    MULTI_CHOICE,
    /** Đúng/Sai */
    TRUE_FALSE,
    /** Điền vào chỗ trống */
    FILL_IN_BLANK,
    /** Sắp xếp trật tự */
    SENTENCE_REORDER,
    /** Tự luận (viết) */
    OPEN_ENDED,
    /** Nghe hiểu */
    LISTENING,
    /** Nói/ phát âm */
    SPEAKING
}
