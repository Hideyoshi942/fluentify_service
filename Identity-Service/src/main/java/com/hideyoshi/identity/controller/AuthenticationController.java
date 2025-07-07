package com.hideyoshi.identity.controller;

import com.hideyoshi.identity.dto.request.AuthenticationRequest;
import com.hideyoshi.identity.dto.request.IntrospectRequest;
import com.hideyoshi.identity.dto.request.LogoutRequest;
import com.hideyoshi.identity.dto.request.RefreshRequest;
import com.hideyoshi.identity.dto.response.ApiResponse;
import com.hideyoshi.identity.dto.response.AuthenticationResponse;
import com.hideyoshi.identity.dto.response.AuthenticationTokenResponse;
import com.hideyoshi.identity.dto.response.IntrospectResponse;
import com.hideyoshi.identity.service.AuthenticationService;
import com.nimbusds.jose.JOSEException;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletResponse;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.experimental.NonFinal;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.text.ParseException;

@RestController
@RequestMapping("/auth")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class AuthenticationController {
    AuthenticationService authenticationService;

    @NonFinal
    @Value("${jwt.refreshable-duration}")
    protected long REFRESHABLE_DURATION;

    @PostMapping("/login")
    ApiResponse<AuthenticationTokenResponse> authenticate(@RequestBody AuthenticationRequest request, HttpServletResponse response) {
        var authResponse = authenticationService.authenticate(request);

        // Set refresh token in HTTP-Only cookie
        Cookie refreshTokenCookie = new Cookie("refreshToken", authResponse.getRefreshToken());
        refreshTokenCookie.setHttpOnly(true);
        refreshTokenCookie.setSecure(false);
        refreshTokenCookie.setPath("/");
        refreshTokenCookie.setMaxAge((int) REFRESHABLE_DURATION);

        response.addCookie(refreshTokenCookie);

        AuthenticationTokenResponse authTokenResponse = AuthenticationTokenResponse.builder()
                .token(authResponse.getToken())
                .expiryTime(authResponse.getExpiryTime())
                .build();

        return ApiResponse.<AuthenticationTokenResponse>builder().result(authTokenResponse).build();
    }

    @PostMapping("/introspect")
    ApiResponse<IntrospectResponse> authenticate(@RequestBody IntrospectRequest request) {
        var result = authenticationService.introspect(request);
        return ApiResponse.<IntrospectResponse>builder().result(result).build();
    }

    @PostMapping("/refresh")
    ApiResponse<AuthenticationResponse> authenticate(@RequestBody RefreshRequest request)
            throws ParseException, JOSEException {
        var result = authenticationService.refreshToken(request);
        return ApiResponse.<AuthenticationResponse>builder().result(result).build();
    }

    @PostMapping("/logout")
    ApiResponse<Void> logout(@RequestBody LogoutRequest request) throws ParseException, JOSEException {
        authenticationService.logout(request);
        return ApiResponse.<Void>builder().build();
    }
}
