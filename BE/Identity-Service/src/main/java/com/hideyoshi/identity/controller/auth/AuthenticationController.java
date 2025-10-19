package com.hideyoshi.identity.controller.auth;

import com.hideyoshi.identity.dto.request.auth.AuthenticationRequest;
import com.hideyoshi.identity.dto.request.auth.ForgotPasswordRequest;
import com.hideyoshi.identity.dto.request.auth.IntrospectRequest;
import com.hideyoshi.identity.dto.request.auth.LogoutRequest;
import com.hideyoshi.identity.dto.request.auth.OutboundAuthenticationMobileRequest;
import com.hideyoshi.identity.dto.request.auth.RefreshRequest;
import com.hideyoshi.identity.dto.request.auth.ResetPasswordRequest;
import com.hideyoshi.identity.dto.request.auth.VerifyForgotPasswordCodeRequest;
import com.hideyoshi.identity.dto.response.auth.AccountResponse;
import com.hideyoshi.identity.dto.response.auth.ApiResponse;
import com.hideyoshi.identity.dto.response.auth.AuthenticationTokenResponse;
import com.hideyoshi.identity.dto.response.auth.IntrospectResponse;
import com.hideyoshi.identity.dto.response.auth.SetPasswordRequest;
import com.hideyoshi.identity.exception.AppException;
import com.hideyoshi.identity.exception.ErrorCode;
import com.hideyoshi.identity.service.auth.AuthenticationService;
import com.nimbusds.jose.JOSEException;
import jakarta.servlet.http.HttpServletResponse;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.experimental.NonFinal;
import org.springframework.data.domain.Page;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseCookie;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CookieValue;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.net.URI;
import java.text.ParseException;
import java.util.List;

@RestController
@RequestMapping("/auth")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class AuthenticationController {
    AuthenticationService authenticationService;

    @NonFinal
    protected String REFRESH_TOKEN_COOKIE_NAME = "refreshToken";

    @GetMapping("/all")
    ApiResponse<Integer> countAllUser() {
        return ApiResponse.<Integer>builder().result(authenticationService.countAllUser()).build();
    }

    @GetMapping("/list")
    ApiResponse<List<AccountResponse>> getListAllUser() {
        return ApiResponse.<List<AccountResponse>>builder().result(authenticationService.getListAllUser()).build();
    }

    @GetMapping
    ApiResponse<Page<AccountResponse>> getAllUser(
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "0") int pageNum,
            @RequestParam(defaultValue = "20") int pageSize,
            @RequestParam(defaultValue = "created_at") String sortField,
            @RequestParam(defaultValue = "DESC") String sortDirection
    ) {
        return ApiResponse.<Page<AccountResponse>>builder().result(authenticationService.getAllUser(keyword, pageNum, pageSize, sortField, sortDirection)).build();
    }

    @PostMapping("/outbound/authentication")
    ResponseEntity<ApiResponse<AuthenticationTokenResponse>> outboundAuthenticate(@RequestParam("code") String code, HttpServletResponse response) {
        var authResponse = authenticationService.outboundAuthenticate(code);

        // Set refresh token in HTTP-Only cookie
        ResponseCookie refreshTokenCookie = ResponseCookie.from(REFRESH_TOKEN_COOKIE_NAME, authResponse.getRefreshToken())
                .httpOnly(true)
                .secure(false)
                .path("/")
                .maxAge((int) authResponse.getRefreshTtlSeconds())
                .build();

        AuthenticationTokenResponse authTokenResponse = AuthenticationTokenResponse.builder()
                .token(authResponse.getToken())
                .expiryTime(authResponse.getExpiryTime())
                .build();

        return ResponseEntity.ok()
                .header(HttpHeaders.SET_COOKIE, refreshTokenCookie.toString())
                .body(ApiResponse.<AuthenticationTokenResponse>builder().result(authTokenResponse).build());
    }

    @PostMapping("/outbound/authentication/mobile")
    ResponseEntity<ApiResponse<AuthenticationTokenResponse>> outboundAuthenticate(@RequestBody OutboundAuthenticationMobileRequest request, HttpServletResponse response) {
        var authResponse = authenticationService.outboundAuthenticateMobile(request);

        // Set refresh token in HTTP-Only cookie
        ResponseCookie refreshTokenCookie = ResponseCookie.from(REFRESH_TOKEN_COOKIE_NAME, authResponse.getRefreshToken())
                .httpOnly(true)
                .secure(false)
                .path("/")
                .maxAge((int) authResponse.getRefreshTtlSeconds())
                .build();

        AuthenticationTokenResponse authTokenResponse = AuthenticationTokenResponse.builder()
                .token(authResponse.getToken())
                .expiryTime(authResponse.getExpiryTime())
                .build();

        return ResponseEntity.ok()
                .header(HttpHeaders.SET_COOKIE, refreshTokenCookie.toString())
                .body(ApiResponse.<AuthenticationTokenResponse>builder().result(authTokenResponse).build());
    }

    @PostMapping("/login")
    ResponseEntity<ApiResponse<AuthenticationTokenResponse>> authenticate(@RequestBody AuthenticationRequest request, HttpServletResponse response) {
        var authResponse = authenticationService.authenticate(request);

        // Set refresh token in HTTP-Only cookie
        ResponseCookie refreshTokenCookie = ResponseCookie.from(REFRESH_TOKEN_COOKIE_NAME, authResponse.getRefreshToken())
                        .httpOnly(true)
                        .secure(false)
                        .path("/")
                        .maxAge((int) authResponse.getRefreshTtlSeconds())
                        .build();

        AuthenticationTokenResponse authTokenResponse = AuthenticationTokenResponse.builder()
                .token(authResponse.getToken())
                .expiryTime(authResponse.getExpiryTime())
                .role(authResponse.getRole())
                .build();

        return ResponseEntity.ok()
                .header(HttpHeaders.SET_COOKIE, refreshTokenCookie.toString())
                .body(ApiResponse.<AuthenticationTokenResponse>builder().result(authTokenResponse).build());
    }

    @PostMapping("/introspect")
    ApiResponse<IntrospectResponse> authenticate(@RequestBody IntrospectRequest request) throws ParseException {
        var result = authenticationService.introspect(request);
        return ApiResponse.<IntrospectResponse>builder().result(result).build();
    }

    @PostMapping("/refresh")
    ApiResponse<AuthenticationTokenResponse> authenticate(@RequestBody RefreshRequest request, @CookieValue("refreshToken") String refreshToken)
            throws ParseException, JOSEException {
        var result = authenticationService.refreshToken(request, refreshToken);
        return ApiResponse.<AuthenticationTokenResponse>builder().result(result).build();
    }

    @GetMapping("/registration/verify")
    ResponseEntity<ApiResponse<Void>> verifyEmail(@RequestParam String tokenEmail) {
        try {
            authenticationService.verifyEmail(tokenEmail);
        } catch (ParseException | JOSEException ignored) {
            throw new AppException(ErrorCode.UNAUTHENTICATED);
        }
        return ResponseEntity.status(HttpStatus.FOUND)
                .location(URI.create("http://localhost:3000/verify-email"))
                .build();
    }

    @PostMapping("/logout")
    ResponseEntity<ApiResponse<Void>> logout(@RequestBody LogoutRequest request, @CookieValue("refreshToken") String refreshToken) throws ParseException, JOSEException {
        authenticationService.logout(request, refreshToken);
        ResponseCookie deleteCookie = ResponseCookie.from(REFRESH_TOKEN_COOKIE_NAME, "")
                .httpOnly(true)
                .secure(false)
                .path("/")
                .maxAge(0)
                .build();

        return ResponseEntity.ok()
                .header(HttpHeaders.SET_COOKIE, deleteCookie.toString())
                .body(ApiResponse.<Void>builder().build());
    }

    @PostMapping("/forgot-password")
    ApiResponse<Void> forgotPassword(@RequestBody ForgotPasswordRequest request) {
        authenticationService.forgotPassword(request);
        return ApiResponse.<Void>builder().build();
    }

    @PostMapping("/verify-forgot-password-code")
    ApiResponse<Void> verifyForgotPasswordCode(@RequestBody VerifyForgotPasswordCodeRequest request) {
        authenticationService.verifyForgotPasswordCode(request);
        return ApiResponse.<Void>builder().build();
    }

    @PostMapping("/reset-password")
    ApiResponse<Void> resetPassword(@RequestBody ResetPasswordRequest request) {
        authenticationService.resetPassword(request);
        return ApiResponse.<Void>builder().build();
    }

    @PostMapping("/set-password")
    ApiResponse<Void> setPassword(@RequestBody SetPasswordRequest request) {
        authenticationService.setPassword(request);
        return ApiResponse.<Void>builder().build();
    }
}
