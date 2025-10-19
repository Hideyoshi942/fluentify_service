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
    COURSE_NOT_EXISTED(1004, "Course not found", HttpStatus.BAD_REQUEST),
    COURSE_NOT_FOUND(1005, "Course not found", HttpStatus.NOT_FOUND),
    COURSE_ALREADY_EXISTS(1006, "Course already exists", HttpStatus.BAD_REQUEST),
    TOPIC_NOT_FOUND(1007, "Topic not found", HttpStatus.NOT_FOUND),
    LESSON_NOT_FOUND(1008, "Lesson not found", HttpStatus.NOT_FOUND),
    LESSON_ORDER_INDEX_EXISTS(1009, "Lesson order index already exists", HttpStatus.BAD_REQUEST),
    LESSON_CONTENT_NOT_FOUND(1010, "Lesson content not found", HttpStatus.NOT_FOUND),
    EXERCISE_NOT_FOUND(1011, "Exercise not found", HttpStatus.NOT_FOUND),
    QUESTION_NOT_FOUND(1012, "Question not found", HttpStatus.NOT_FOUND),
    OPTION_NOT_FOUND(1013, "Option not found", HttpStatus.NOT_FOUND),
    FILE_NOT_FOUND(1014, "File not found", HttpStatus.NOT_FOUND),
    COURSE_SECTION_NOT_FOUND(1015, "Course section not found", HttpStatus.NOT_FOUND),
    COURSE_SECTION_ALREADY_EXISTS(1016, "Course section not found", HttpStatus.BAD_REQUEST),
    LESSON_ALREADY_EXISTS(1017, "Lesson already exists", HttpStatus.BAD_REQUEST),
    EXERCISE_ALREADY_EXISTS(1018, "Exercise already exists", HttpStatus.BAD_REQUEST),
    QUESTION_ALREADY_EXISTS(1019, "Question already exists", HttpStatus.BAD_REQUEST),
    COURSE_IMPORT_FAILED(1020, "Course import failed", HttpStatus.BAD_REQUEST),
    COURSE_IMPORT_EMPTY_FILE(1021, "Course import is empty file", HttpStatus.BAD_REQUEST),
    COURSE_IMPORT_INVALID_FORMAT(1022, "Course import invalid format", HttpStatus.BAD_REQUEST),
    COURSE_IMPORT_INVALID_ROW(1023, "Course import invalid row", HttpStatus.BAD_REQUEST),
    COURSE_IMPORT_DUPLICATE_ORDER_INDEX(1024, "Course import duplicate order index", HttpStatus.BAD_REQUEST),
    COURSE_IMPORT_DUPLICATE_TITLE(1025, "Course import duplicate title", HttpStatus.BAD_REQUEST),
    LESSON_IMPORT_INVALID_ROW(1026, "Lesson import invalid row", HttpStatus.BAD_REQUEST),
    LESSON_IMPORT_DUPLICATE_ORDER_INDEX(1027, "Lesson import duplicate order index", HttpStatus.BAD_REQUEST),
    LESSON_IMPORT_DUPLICATE_TITLE(1028, "Lesson import duplicate title", HttpStatus.BAD_REQUEST),
    LESSON_IMPORT_FAILED(1029, "Lesson import failed", HttpStatus.BAD_REQUEST),
    EXERCISE_IMPORT_INVALID_FORMAT(1030, "Exercise import invalid format", HttpStatus.BAD_REQUEST),
    EXERCISE_IMPORT_INVALID_ROW(1031, "Exercise import invalid row", HttpStatus.BAD_REQUEST),
    EXERCISE_IMPORT_DUPLICATE_TITLE(1032, "Exercise import duplicate title", HttpStatus.BAD_REQUEST),
    EXERCISE_IMPORT_FAILED(1033, "Exercise import duplicate title", HttpStatus.BAD_REQUEST),
    EXERCISE_QUESTION_IMPORT_FAILED(1034, "Exercise question import failed", HttpStatus.BAD_REQUEST),
    EXERCISE_QUESTION_IMPORT_INVALID_ROW(1035, "Exercise question import invalid row", HttpStatus.BAD_REQUEST),
    EXERCISE_QUESTION_IMPORT_DUPLICATE_ORDER_INDEX(1036, "Exercise question import duplicate order index", HttpStatus.BAD_REQUEST),
    EXERCISE_QUESTION_IMPORT_DUPLICATE_TEXT(1037, "Exercise question import duplicate text", HttpStatus.BAD_REQUEST),
    EXERCISE_QUESTION_IMPORT_INVALID_FORMAT(1038, "Exercise question import invalid format", HttpStatus.BAD_REQUEST),
    EXERCISE_QUESTION_IMPORT_EMPTY_FILE(1039, "Exercise question import empty file", HttpStatus.BAD_REQUEST),
    ANSWER_IMPORT_NO_CORRECT(1040, "Answer import no correct", HttpStatus.BAD_REQUEST),
    ANSWER_IMPORT_FAILED(1041, "Answer import failed", HttpStatus.BAD_REQUEST),
    ANSWER_IMPORT_DUPLICATE_TEXT(1042, "Answer import duplicate text", HttpStatus.BAD_REQUEST),
    ANSWER_IMPORT_INVALID_ROW(1043, "Answer import invalid row", HttpStatus.BAD_REQUEST),
    ANSWER_IMPORT_EMPTY_FILE(1044, "Answer import empty file", HttpStatus.BAD_REQUEST),
    ANSWER_IMPORT_INVALID_FORMAT(1045, "Answer import invalid format", HttpStatus.BAD_REQUEST),
    EXERCISE_QUESTION_NOT_FOUND(1046, "Exercise question not found", HttpStatus.BAD_REQUEST),
    USER_EXERCISE_ATTEMPT_NOT_FOUND(1047, "User exercise attempt not found", HttpStatus.NOT_FOUND),
    USER_EXERCISE_RESULT_NOT_FOUND(1048, "User exercise result not found", HttpStatus.NOT_FOUND),
    USER_QUESTION_ATTEMPT_NOT_FOUND(1049, "User question attempt not found", HttpStatus.NOT_FOUND),
    INVALID_INPUT(1050, "Invalid input", HttpStatus.BAD_REQUEST),
    INVALID_FILE(1051, "Invalid file", HttpStatus.BAD_REQUEST),
    DUPLICATE_ORDER_INDEX(1052, "Duplicate order index", HttpStatus.BAD_REQUEST),
    EXERCISE_ANSWER_NOT_FOUND(1053, "Exercise answer not found", HttpStatus.NOT_FOUND),
    VALIDATION_ERROR(1054, "Validation error", HttpStatus.BAD_REQUEST),
    PLACEMENT_ANSWER_NOT_FOUND(1055, "Placement answer not found", HttpStatus.NOT_FOUND),
    FILE_EMPTY(1056, "File empty", HttpStatus.BAD_REQUEST),
    PLACEMENT_QUESTION_NOT_FOUND(1057, "Placement question not found", HttpStatus.NOT_FOUND),
    FILE_IMPORT_FAILED(1058, "Import file failed", HttpStatus.BAD_REQUEST),
    PLACEMENT_QUESTION_ALREADY_EXISTS(1059, "Placement question already exists", HttpStatus.BAD_REQUEST),
    PLACEMENT_NOT_FOUND(1060, "Placement not found", HttpStatus.NOT_FOUND),
    PLACEMENT_ALREADY_EXISTS(1061, "Placement already exists", HttpStatus.BAD_REQUEST),
    PLACEMENT_ATTEMPT_NOT_FOUND(1062, "Placement attempt not found", HttpStatus.NOT_FOUND);

    ErrorCode(int code, String message, HttpStatusCode statusCode) {
        this.code = code;
        this.message = message;
        this.statusCode = statusCode;
    }

    private final int code;
    private final String message;
    private final HttpStatusCode statusCode;
}
