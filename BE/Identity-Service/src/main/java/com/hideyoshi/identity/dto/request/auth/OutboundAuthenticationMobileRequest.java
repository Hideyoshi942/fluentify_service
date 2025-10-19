package com.hideyoshi.identity.dto.request.auth;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class OutboundAuthenticationMobileRequest {
    String name;
    String email;
    String photoUrl;
}
