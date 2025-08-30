package com.hideyoshi.identity.dto.request.auth;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class VerifyForgotPasswordCodeRequest {
    private String email;
    private String code;
}
