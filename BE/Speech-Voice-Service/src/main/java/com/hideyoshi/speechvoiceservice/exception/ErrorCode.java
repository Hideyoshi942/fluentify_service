package com.hideyoshi.speechvoiceservice.exception;

import lombok.Getter;
import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;

@Getter
public enum ErrorCode {
    UNCATEGORIZED_EXCEPTION(9999, "Uncategorized error", HttpStatus.INTERNAL_SERVER_ERROR),
    INVALID_KEY(1001, "Uncategorized error", HttpStatus.BAD_REQUEST),
    UNAUTHENTICATED(1002, "Unauthenticated", HttpStatus.UNAUTHORIZED),
    UNAUTHORIZED(1003, "You do not have permission", HttpStatus.FORBIDDEN),
    FILE_NOT_FOUND(1004, "File not found", HttpStatus.NOT_FOUND),
    WRITING_NOT_FOUND(1005, "Writing not found", HttpStatus.NOT_FOUND),
    FILE_EMPTY(1006, "File empty", HttpStatus.BAD_REQUEST),
    SPEAKING_ALREADY_EXISTS(1007, "Speaking already exists", HttpStatus.BAD_REQUEST),
    SPEAKING_NOT_FOUND(1008, "Speaking not found", HttpStatus.NOT_FOUND),
    PRONOUNCE_EXISTS(1009, "Pronounce exists", HttpStatus.BAD_REQUEST),
    PRONOUNCE_NOT_FOUND(1010, "Pronounce not found", HttpStatus.NOT_FOUND),
    SPEAKING_TURN_NOT_FOUND(1011, "Speaking turn not found", HttpStatus.NOT_FOUND);

    ErrorCode(int code, String message, HttpStatusCode statusCode) {
        this.code = code;
        this.message = message;
        this.statusCode = statusCode;
    }

    private final int code;
    private final String message;
    private final HttpStatusCode statusCode;
}
