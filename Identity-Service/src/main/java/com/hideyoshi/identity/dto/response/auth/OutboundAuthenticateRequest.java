package com.hideyoshi.identity.dto.response.auth;

import com.hideyoshi.identity.constant.ClientPlatform;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class OutboundAuthenticateRequest {
    private String code;
    private ClientPlatform platform;
}
