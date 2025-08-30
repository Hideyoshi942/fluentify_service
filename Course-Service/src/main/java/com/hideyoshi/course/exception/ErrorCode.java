package com.hideyoshi.course.exception;

import lombok.Getter;
import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;

@Getter
public enum ErrorCode {
    UNCATEGORIZED_EXCEPTION(9999, "Uncategorized error", HttpStatus.INTERNAL_SERVER_ERROR),
    INVALID_KEY(1001, "Uncategorized error", HttpStatus.BAD_REQUEST),
    UNAUTHENTICATED(1002, "Unauthenticated", HttpStatus.UNAUTHORIZED),
    UNAUTHORIZED(1003, "You do not have permission", HttpStatus.FORBIDDEN),
    COURSE_NOT_EXISTED(1004, "Courses not found", HttpStatus.BAD_REQUEST),
    COURSE_NOT_FOUND(1005, "Courses not found", HttpStatus.NOT_FOUND),
    COURSE_ALREADY_EXISTS(1006, "Courses already exists", HttpStatus.BAD_REQUEST),
    TOPIC_NOT_FOUND(1007, "Topic not found", HttpStatus.NOT_FOUND),
    LESSON_NOT_FOUND(1008, "Lessons not found", HttpStatus.NOT_FOUND),
    LESSON_ORDER_INDEX_EXISTS(1009, "Lessons order index already exists", HttpStatus.BAD_REQUEST),
    LESSON_CONTENT_NOT_FOUND(1010, "Lessons content not found", HttpStatus.NOT_FOUND),
    EXERCISE_NOT_FOUND(1011, "Exercise not found", HttpStatus.NOT_FOUND),
    QUESTION_NOT_FOUND(1012, "Question not found", HttpStatus.NOT_FOUND),
    OPTION_NOT_FOUND(1013, "Option not found", HttpStatus.NOT_FOUND),
    FILE_NOT_FOUND(1014, "File not found", HttpStatus.NOT_FOUND),
    COURSE_SECTION_NOT_FOUND(1015, "Course section not found", HttpStatus.NOT_FOUND),
    COURSE_SECTION_ALREADY_EXISTS(1016, "Course section not found", HttpStatus.BAD_REQUEST),
    LESSON_ALREADY_EXISTS(1017, "Lesson already exists", HttpStatus.BAD_REQUEST),
    EXERCISE_ALREADY_EXISTS(1018, "Exercise already exists", HttpStatus.BAD_REQUEST);

    ErrorCode(int code, String message, HttpStatusCode statusCode) {
        this.code = code;
        this.message = message;
        this.statusCode = statusCode;
    }

    private final int code;
    private final String message;
    private final HttpStatusCode statusCode;
}
