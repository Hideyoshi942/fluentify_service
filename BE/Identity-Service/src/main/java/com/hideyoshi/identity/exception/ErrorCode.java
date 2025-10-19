package com.hideyoshi.identity.exception;

import lombok.Getter;
import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;

@Getter
public enum ErrorCode {
    UNCATEGORIZED_EXCEPTION(9999, "Uncategorized error", HttpStatus.INTERNAL_SERVER_ERROR),
    INVALID_KEY(1001, "Uncategorized error", HttpStatus.BAD_REQUEST),
    USER_EXISTED(1002, "User existed", HttpStatus.BAD_REQUEST),
    USERNAME_INVALID(1003, "Username must be at least {min} characters", HttpStatus.BAD_REQUEST),
    INVALID_PASSWORD(1004, "Password must be at least {min} characters", HttpStatus.BAD_REQUEST),
    USER_NOT_EXISTED(1005, "User not existed", HttpStatus.NOT_FOUND),
    UNAUTHENTICATED(1006, "Unauthenticated", HttpStatus.UNAUTHORIZED),
    UNAUTHORIZED(1007, "You do not have permission", HttpStatus.FORBIDDEN),
    INVALID_DOB(1008, "Your age must be at least {min}", HttpStatus.BAD_REQUEST),
    INVALID_EMAIL(1009, "Invalid email address", HttpStatus.BAD_REQUEST),
    EMAIL_IS_REQUIRED(1009, "Email is required", HttpStatus.BAD_REQUEST),
    USER_LOCKED(1010, "User locked", HttpStatus.FORBIDDEN),
    INVALID_REFRESH_TOKEN(1011, "Invalid refresh token", HttpStatus.UNAUTHORIZED),
    REFRESH_TOKEN_EXPIRED(1012, "Refresh token expired", HttpStatus.UNAUTHORIZED),
    COUNTRY_IS_REQUIRED(1013, "Country is required", HttpStatus.BAD_REQUEST),
    TOKEN_IS_REVOKED(1014, "Token is required", HttpStatus.BAD_REQUEST),
    FILE_NOT_FOUND(1015, "File not found", HttpStatus.NOT_FOUND),
    PASSWORD_EXISTED(1016, "Password existed", HttpStatus.BAD_REQUEST),
    OTP_INVALID(1017, "OPT invalid", HttpStatus.BAD_REQUEST),
    INVALID_BIRTHDAY(1018, "Invalid birthday", HttpStatus.BAD_REQUEST),
    WRONG_PASSWORD(1019, "Wrong password", HttpStatus.BAD_REQUEST),;

    ErrorCode(int code, String message, HttpStatusCode statusCode) {
        this.code = code;
        this.message = message;
        this.statusCode = statusCode;
    }

    private final int code;
    private final String message;
    private final HttpStatusCode statusCode;
}
