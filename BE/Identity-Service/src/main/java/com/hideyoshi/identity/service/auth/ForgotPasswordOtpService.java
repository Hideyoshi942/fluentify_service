package com.hideyoshi.identity.service.auth;

import lombok.RequiredArgsConstructor;
import org.springframework.cache.Cache;
import org.springframework.cache.CacheManager;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.HexFormat;

@RequiredArgsConstructor
@Service
public class ForgotPasswordOtpService {
    private final CacheManager cacheManager;

    private static final SecureRandom RNG = new SecureRandom();
    private static final int MAX_ATTEMPTS = 5;

    /** Phát OTP: sinh mã 6 số, lưu HASH vào cache (TTL cấu hình từ caffeine), trả về mã plain để gửi email */
    public String issueOtp(String email) {
        String code = generateDigitCode(6);
        String key = keyOf(email);

        cache("otp").put(key, sha256(code));       // lưu hash thay vì plain
        cache("otpAttempts").put(key, 0);          // reset đếm lần thử

        return code;                                // gửi qua email/SMS
    }

    /** Kiểm tra OTP (one-time): đúng thì xoá luôn; sai thì tăng bộ đếm. */
    public boolean verifyOtp(String email, String inputCode) {
        String key = keyOf(email);

        Integer attempts = cache("otpAttempts").get(key, Integer.class);
        if (attempts != null && attempts >= MAX_ATTEMPTS) {
            invalidateAll(key);
            return false; // vượt quá số lần thử
        }

        String storedHash = cache("otp").get(key, String.class);
        boolean ok = storedHash != null && storedHash.equals(sha256(inputCode));

        if (ok) {
            invalidateAll(key); // one-time
            return true;
        } else {
            int next = (attempts == null ? 0 : attempts) + 1;
            cache("otpAttempts").put(key, next);
            return false;
        }
    }

    // ===== Helpers =====

    private Cache cache(String name) {
        Cache c = cacheManager.getCache(name);
        if (c == null) throw new IllegalStateException("Missing cache: " + name);
        return c;
    }

    private void invalidateAll(String key) {
        cache("otp").evict(key);
        cache("otpAttempts").evict(key);
    }

    private static String keyOf(String email) {
        return email.trim().toLowerCase();
    }

    private static String generateDigitCode(int len) {
        StringBuilder sb = new StringBuilder(len);
        for (int i = 0; i < len; i++) sb.append(RNG.nextInt(10)); // 0..9
        return sb.toString();
    }

    private static String sha256(String s) {
        try {
            var md = MessageDigest.getInstance("SHA-256");
            return HexFormat.of().formatHex(md.digest(s.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
