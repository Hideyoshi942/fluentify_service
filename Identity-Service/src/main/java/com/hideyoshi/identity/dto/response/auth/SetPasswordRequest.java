package com.hideyoshi.identity.dto.response.auth;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class SetPasswordRequest {
    private String email;
    private String password;
}
