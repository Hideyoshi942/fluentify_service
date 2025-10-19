package com.hideyoshi.identity.service.auth;

import com.hideyoshi.event.dto.NotificationEvent;
import com.hideyoshi.identity.constant.AccountStatus;
import com.hideyoshi.identity.constant.PredefinedRole;
import com.hideyoshi.identity.constant.TokenType;
import com.hideyoshi.identity.dto.request.auth.AuthenticationRequest;
import com.hideyoshi.identity.dto.request.auth.ExchangeTokenRequest;
import com.hideyoshi.identity.dto.request.auth.ForgotPasswordRequest;
import com.hideyoshi.identity.dto.request.auth.IntrospectRequest;
import com.hideyoshi.identity.dto.request.auth.LogoutRequest;
import com.hideyoshi.identity.dto.request.auth.OutboundAuthenticationMobileRequest;
import com.hideyoshi.identity.dto.request.auth.RefreshRequest;
import com.hideyoshi.identity.dto.request.auth.ResetPasswordRequest;
import com.hideyoshi.identity.dto.request.auth.VerifyForgotPasswordCodeRequest;
import com.hideyoshi.identity.dto.response.auth.AccountResponse;
import com.hideyoshi.identity.dto.response.auth.AuthenticationResponse;
import com.hideyoshi.identity.dto.response.auth.AuthenticationTokenResponse;
import com.hideyoshi.identity.dto.response.auth.IntrospectResponse;
import com.hideyoshi.identity.dto.response.auth.SetPasswordRequest;
import com.hideyoshi.identity.entity.auth.InvalidatedToken;
import com.hideyoshi.identity.entity.auth.Role;
import com.hideyoshi.identity.entity.auth.Token;
import com.hideyoshi.identity.entity.auth.User;
import com.hideyoshi.identity.entity.user.UserProfile;
import com.hideyoshi.identity.exception.AppException;
import com.hideyoshi.identity.exception.ErrorCode;
import com.hideyoshi.identity.repository.auth.InvalidatedTokenRepository;
import com.hideyoshi.identity.repository.auth.TokenRepository;
import com.hideyoshi.identity.repository.auth.UserRepository;
import com.hideyoshi.identity.repository.httpClient.OutboundIdentityClient;
import com.hideyoshi.identity.repository.httpClient.OutboundUserClient;
import com.hideyoshi.identity.repository.user.UserProfileRepository;
import com.nimbusds.jose.JOSEException;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.JWSObject;
import com.nimbusds.jose.JWSVerifier;
import com.nimbusds.jose.Payload;
import com.nimbusds.jose.crypto.MACSigner;
import com.nimbusds.jose.crypto.MACVerifier;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.experimental.NonFinal;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.util.CollectionUtils;

import java.text.ParseException;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.Date;
import java.util.HashSet;
import java.util.List;
import java.util.Objects;
import java.util.Set;
import java.util.StringJoiner;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class AuthenticationService {
    UserRepository userRepository;
    InvalidatedTokenRepository invalidatedTokenRepository;
    TokenRepository tokenRepository;
    OutboundIdentityClient outboundIdentityClient;
    OutboundUserClient outboundUserClient;

    @NonFinal
    @Value("${jwt.signerKey}")
    protected String SIGNER_KEY;

    @NonFinal
    @Value("${jwt.valid-duration}")
    protected long VALID_DURATION;

    @NonFinal
    @Value("${jwt.refreshable-duration}")
    protected long REFRESHABLE_DURATION;

    @NonFinal
    @Value("${jwt.remember-me-duration}")
    protected long REMEMBER_ME_DURATION;

    @NonFinal
    @Value("${outbound.identity.client-id}")
    protected String CLIENT_ID;

    @NonFinal
    @Value("${outbound.identity.client-secret}")
    protected String CLIENT_SECRET;

    @NonFinal
    @Value("${outbound.identity.redirect-uri}")
    protected String REDIRECT_URI;

    @NonFinal
    protected String GRANT_TYPE = "authorization_code";

    PasswordEncoder passwordEncoder;

    private static final String ACCESS_TOKEN_TYPE = "access";
    private static final String REFRESH_TOKEN_TYPE = "refresh";

    ForgotPasswordOtpService forgotPasswordOtpService;

    UserProfileRepository userProfileRepository;

    KafkaTemplate<String, Object> kafkaTemplate;

    public IntrospectResponse introspect(IntrospectRequest request) throws ParseException {
        var token = request.getToken();
        boolean isValid = true;
        SignedJWT signedJWT = null;

        try {
            signedJWT = verifyToken(token, false);
        } catch (AppException | JOSEException | ParseException e) {
            isValid = false;
        }

        return IntrospectResponse.builder().valid(isValid).userId(Objects.isNull(signedJWT) ? null : signedJWT.getJWTClaimsSet().getSubject() ).build();
    }

    public AuthenticationResponse authenticate(AuthenticationRequest request) throws RuntimeException {

        User user = userRepository.findByEmail(request.getEmail()).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        if (!user.isEmailVerified()) {
            throw new AppException(ErrorCode.USER_LOCKED);
        }

        if (!passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            throw new AppException(ErrorCode.UNAUTHENTICATED);
        }

        // Revoke cả Access và Refresh Token cũ
        revokeAllUserTokens(user);

        // Tạo Access Token + Refresh Token
        String accessToken = generateToken(user, VALID_DURATION, false);
        String refreshToken = generateToken(user, REFRESHABLE_DURATION, true);
        long refreshTtlSeconds = request.isRememberMe() ? REMEMBER_ME_DURATION : REFRESHABLE_DURATION;
        Set<Role> roles = user.getRoles();
        String role = roles.stream()
                .map(Role::getName)
                .findFirst()
                .orElse(null);

        try {
            var verifyToken = verifyToken(accessToken, true);
            var verifyRefreshToken = verifyToken(refreshToken, true);
            saveUserToken(user, verifyToken.getJWTClaimsSet().getJWTID(), TokenType.ACCESS);
            saveUserToken(user, verifyRefreshToken.getJWTClaimsSet().getJWTID(), TokenType.REFRESH);
        } catch (JOSEException | ParseException ignored) {
            throw new AppException(ErrorCode.UNAUTHENTICATED);
        }

        log.info("User [{}] authenticated successfully", user.getEmail());

        UserProfile userProfile = userProfileRepository.findByEmail(user.getEmail()).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        LocalDate today = LocalDate.now();

        Integer streak = userProfile.getLearningStreak() == null ? 0 : userProfile.getLearningStreak();
        Integer longest = userProfile.getLongestStreak() == null ? 0 : userProfile.getLongestStreak();
        LocalDate last = userProfile.getLastStudyDate();

        if (last == null) {
            streak = 1;
            userProfile.setLastStudyDate(today);
        } else if (today.isEqual(last)) {
            // đã tính hôm nay rồi -> giữ nguyên
        } else if (today.isEqual(last.plusDays(1))) {
            streak = streak + 1;
            userProfile.setLastStudyDate(today);
        } else if (today.isAfter(last.plusDays(1))) {
            streak = 1;
            userProfile.setLastStudyDate(today);
        } else {
            // today < last -> bỏ qua
        }

        longest = Math.max(longest, streak);
        userProfile.setLearningStreak(streak);
        userProfile.setLongestStreak(longest);
        userProfile.setAccountStatus(AccountStatus.ACTIVE);

        userProfileRepository.save(userProfile);

        return AuthenticationResponse.builder()
                .token(accessToken)
                .refreshToken(refreshToken)
                .refreshTtlSeconds(refreshTtlSeconds)
                .expiryTime(new Date(Instant.now().plus(VALID_DURATION, ChronoUnit.SECONDS).toEpochMilli()))
                .role(role)
                .build();
    }

    public void logout(LogoutRequest request, String refreshToken) throws ParseException, JOSEException {
        try {
            var signToken = verifyToken(request.getToken(), true);
            var signRefreshToken = verifyToken(refreshToken, true);

            String jitToken = signToken.getJWTClaimsSet().getJWTID();
            Date expiryTimeToken = signToken.getJWTClaimsSet().getExpirationTime();
            String typeToken = signToken.getJWTClaimsSet().getStringClaim("type");

            String jitRefreshToken = signRefreshToken.getJWTClaimsSet().getJWTID();
            Date expiryRefreshTimeToken = signRefreshToken.getJWTClaimsSet().getExpirationTime();
            String typeRefreshToken = signRefreshToken.getJWTClaimsSet().getStringClaim("type");

            String userId = SecurityContextHolder.getContext().getAuthentication().getName();

            InvalidatedToken invalidatedToken = InvalidatedToken.builder().id(jitToken).expiryTime(expiryTimeToken).type(typeToken).user(User.builder().id(userId).build()).build();

            InvalidatedToken invalidatedRefreshToken = InvalidatedToken.builder().id(jitRefreshToken).expiryTime(expiryRefreshTimeToken).type(typeRefreshToken).user(User.builder().id(userId).build()).build();

            UserProfile userProfile = userProfileRepository.findByEmail(signToken.getJWTClaimsSet().getStringClaim("email")).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));
            userProfile.setAccountStatus(AccountStatus.INACTIVE);
            userProfileRepository.save(userProfile);

            invalidatedTokenRepository.save(invalidatedToken);
            invalidatedTokenRepository.save(invalidatedRefreshToken);
        } catch (AppException exception) {
            log.info("Token already expired");
        }
    }

    public AuthenticationTokenResponse refreshToken(RefreshRequest request, String refreshToken) throws ParseException, JOSEException {

        // check refresh token
        var verifyRefreshToken = verifyToken(refreshToken, true);
        if (verifyRefreshToken.getJWTClaimsSet().getExpirationTime().before(new Date())) {
            throw new AppException(ErrorCode.REFRESH_TOKEN_EXPIRED);
        }

        var signedJWT = verifyToken(request.getToken(), true);

        var jit = signedJWT.getJWTClaimsSet().getJWTID();
        var expiryTime = signedJWT.getJWTClaimsSet().getExpirationTime();
        var typeToken = signedJWT.getJWTClaimsSet().getClaim("type").toString();

        InvalidatedToken invalidatedToken = InvalidatedToken.builder().id(jit).expiryTime(expiryTime).type(typeToken).user(User.builder().id(SecurityContextHolder.getContext().getAuthentication().getName()).build()).build();

        invalidatedTokenRepository.save(invalidatedToken);

        var userId = signedJWT.getJWTClaimsSet().getSubject();

        var user = userRepository.findById(userId).orElseThrow(() -> new AppException(ErrorCode.UNAUTHENTICATED));

        var token = generateToken(user, VALID_DURATION, false);

        return AuthenticationTokenResponse.builder().token(token).expiryTime(new Date(Instant.now().plus(VALID_DURATION, ChronoUnit.SECONDS).toEpochMilli())).build();
    }

    private String generateToken(User user, long duration, boolean isRefresh) {
        JWSHeader header = new JWSHeader(JWSAlgorithm.HS512);

        JWTClaimsSet jwtClaimsSet = new JWTClaimsSet.Builder()
                .subject(user.getId())                 // sub = id
                .issuer("hideyoshi.com")
                .issueTime(new Date())
                .expirationTime(Date.from(Instant.now().plus(duration, ChronoUnit.SECONDS)))
                .jwtID(UUID.randomUUID().toString())
                .claim("email", user.getEmail())       // thêm email
                .claim("scope", buildScope(user))
                .claim("type", isRefresh ? REFRESH_TOKEN_TYPE : ACCESS_TOKEN_TYPE)
                .build();

        Payload payload = new Payload(jwtClaimsSet.toJSONObject());

        JWSObject jwsObject = new JWSObject(header, payload);

        try {
            jwsObject.sign(new MACSigner(SIGNER_KEY.getBytes()));
            return jwsObject.serialize();
        } catch (JOSEException e) {
            log.error("Cannot create token", e);
            throw new AppException(ErrorCode.UNAUTHENTICATED);
        }
    }

    private String buildScope(User user) {
        StringJoiner stringJoiner = new StringJoiner(" ");

        if (!CollectionUtils.isEmpty(user.getRoles())) user.getRoles().forEach(role -> {
            stringJoiner.add("ROLE_" + role.getName());
            if (!CollectionUtils.isEmpty(role.getPermissions()))
                role.getPermissions().forEach(permission -> stringJoiner.add(permission.getName()));
        });

        return stringJoiner.toString();
    }

    private SignedJWT verifyToken(String token, boolean isRefresh) throws JOSEException, ParseException {
        JWSVerifier verifier = new MACVerifier(SIGNER_KEY.getBytes());

        SignedJWT signedJWT = SignedJWT.parse(token);

        Date expiryTime = (isRefresh) ? new Date(signedJWT.getJWTClaimsSet().getIssueTime().toInstant().plus(REFRESHABLE_DURATION, ChronoUnit.SECONDS).toEpochMilli()) : signedJWT.getJWTClaimsSet().getExpirationTime();

        var verified = signedJWT.verify(verifier);

        if (!(verified && expiryTime.after(new Date()))) throw new AppException(ErrorCode.UNAUTHENTICATED);

        if (tokenRepository.existsByToken(signedJWT.getJWTClaimsSet().getJWTID())) {
            var tokenRevoked = tokenRepository.findByToken(signedJWT.getJWTClaimsSet().getJWTID());
            if (tokenRevoked.isRevoked()) throw new AppException(ErrorCode.UNAUTHENTICATED);
        }

        if (invalidatedTokenRepository.existsById(signedJWT.getJWTClaimsSet().getJWTID()))
            throw new AppException(ErrorCode.UNAUTHENTICATED);

        return signedJWT;
    }

    private void revokeAllUserTokens(User user) {
        var validTokens = tokenRepository.findAllValidTokensByUser(user);
        if (validTokens.isEmpty()) return;

        validTokens.forEach(token -> {
            token.setExpired(true);
            token.setRevoked(true);
        });
        tokenRepository.saveAll(validTokens);
    }

    private void saveUserToken(User user, String tokenValue, String tokenType) {
        Token token = new Token();
        token.setToken(tokenValue);
        token.setTokenType(tokenType);
        token.setExpired(false);
        token.setRevoked(false);
        token.setUser(user);
        tokenRepository.save(token);
    }

    public AuthenticationResponse outboundAuthenticate(String code) {
        var response = outboundIdentityClient.exchangeToken(ExchangeTokenRequest.builder()
                .code(code)
                .clientId(CLIENT_ID)
                .clientSecret(CLIENT_SECRET)
                .redirectUri(REDIRECT_URI)
                .grantType(GRANT_TYPE)
                .build());

        log.info("TOKEN RESPONSE {}", response);

        // Get user info
        var userInfo = outboundUserClient.getUserInfo("json", response.getAccessToken());

        log.info("User Info {}", userInfo);

        Set<Role> roles = new HashSet<>();
        roles.add(Role.builder().name(PredefinedRole.USER_ROLE).build());

        final AtomicBoolean userCreated = new AtomicBoolean(false);
        final AtomicBoolean profileCreated = new AtomicBoolean(false);

        // Onboard user
        var user = userRepository
                .findByEmail(userInfo.getEmail())
                .orElseGet(() -> {
                    var u = userRepository.save(User.builder()
                            .username(userInfo.getName())
                            .email(userInfo.getEmail())
                            .createdAt(LocalDateTime.now())
                            .emailVerified(userInfo.isVerifiedEmail())
                            .roles(roles)
                            .build());
                    userCreated.set(true);
                    return u;
                });

        var userProfile = userProfileRepository.findByEmail(user.getEmail())
                .orElseGet(() -> {
                    var up = userProfileRepository.save(UserProfile.builder()
                            .email(user.getEmail())
                            .username(user.getUsername())
                            .avatarUrl(userInfo.getPicture())
                            .createdAt(LocalDateTime.now())
                            .userId(user)
                            .firstPlacementDone(false)
                            .build());
                    profileCreated.set(true);
                    return up;
                });

        NotificationEvent notificationEventSystem = NotificationEvent.builder()
                .channel("SYSTEM")
                .recipient(user.getId())
                .subject("Tạo tài khoản")
                .body("Người dùng " + user.getUsername() + " vừa tạo tài khoản!")
                .build();

        NotificationEvent notificationEventUser = NotificationEvent.builder()
                .channel("IN-APP")
                .recipient(user.getId())
                .subject("Chào mừng đến với Fluently!")
                .body("Xin chào " + user.getUsername() + "!\n"
                        + "Chào mừng bạn đã gia nhập cộng đồng Fluently!\n"
                        + "Từ bây giờ, bạn có thể bắt đầu hành trình học ngoại ngữ cùng AI, luyện nói, viết, nghe, đọc với sự hỗ trợ thông minh và cá nhân hóa.\n"
                        + "Hãy khám phá khóa học đầu tiên ngay hôm nay để trải nghiệm.\n"
                        + "Chúc bạn học tập hiệu quả,\n"
                        + "Đội ngũ Fluently"
                )
                .build();

        if (userCreated.get() && profileCreated.get()) {
            // Publish message to kafka
            kafkaTemplate.send("notification-system", notificationEventSystem);
            kafkaTemplate.send("notification-user", notificationEventUser);
        }

        LocalDate today = LocalDate.now();

        Integer streak = userProfile.getLearningStreak() == null ? 0 : userProfile.getLearningStreak();
        Integer longest = userProfile.getLongestStreak() == null ? 0 : userProfile.getLongestStreak();
        LocalDate last = userProfile.getLastStudyDate();

        if (last == null) {
            streak = 1;
            userProfile.setLastStudyDate(today);
        } else if (today.isEqual(last)) {
            // đã tính hôm nay rồi -> giữ nguyên
        } else if (today.isEqual(last.plusDays(1))) {
            streak = streak + 1;
            userProfile.setLastStudyDate(today);
        } else if (today.isAfter(last.plusDays(1))) {
            streak = 1;
            userProfile.setLastStudyDate(today);
        } else {
            // today < last -> bỏ qua
        }

        longest = Math.max(longest, streak);
        userProfile.setLearningStreak(streak);
        userProfile.setLongestStreak(longest);
        userProfile.setAccountStatus(AccountStatus.ACTIVE);

        userProfileRepository.save(userProfile);

        // Generate token
        var accessToken = generateToken(user, VALID_DURATION, false);
        var refreshToken = generateToken(user, REFRESHABLE_DURATION, true);

        try {
            var verifyToken = verifyToken(accessToken, true);
            var verifyRefreshToken = verifyToken(refreshToken, true);
            saveUserToken(user, verifyToken.getJWTClaimsSet().getJWTID(), TokenType.ACCESS);
            saveUserToken(user, verifyRefreshToken.getJWTClaimsSet().getJWTID(), TokenType.REFRESH);
        } catch (JOSEException | ParseException ignored) {
            throw new AppException(ErrorCode.UNAUTHENTICATED);
        }

        return AuthenticationResponse.builder().token(accessToken).refreshToken(refreshToken).expiryTime(new Date(Instant.now().plus(VALID_DURATION, ChronoUnit.SECONDS).toEpochMilli())).build();
    }

    public String generateTokenEmail(User user) {
        return generateToken(user, VALID_DURATION, false);
    }

    public void verifyEmail(String tokenEmail) throws ParseException, JOSEException {
        var exchangeToken = verifyToken(tokenEmail, false);
        if (exchangeToken.getJWTClaimsSet().getExpirationTime().before(new Date())) {
            throw new AppException(ErrorCode.REFRESH_TOKEN_EXPIRED);
        }
        var userId = exchangeToken.getJWTClaimsSet().getSubject();
        var user = userRepository.findById(userId).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));
        user.setEmailVerified(true);
        userRepository.save(user);
        String jitToken = exchangeToken.getJWTClaimsSet().getJWTID();
        Date expiryTimeToken = exchangeToken.getJWTClaimsSet().getExpirationTime();
        String typeToken = exchangeToken.getJWTClaimsSet().getStringClaim("type");
        InvalidatedToken invalidatedToken = InvalidatedToken.builder().id(jitToken).expiryTime(expiryTimeToken).type(typeToken).user(User.builder().id(userId).build()).build();
        invalidatedTokenRepository.save(invalidatedToken);
    }

    public void forgotPassword(ForgotPasswordRequest request) {
        var user = userRepository.findByEmail(request.getEmail()).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));
        String code = forgotPasswordOtpService.issueOtp(user.getEmail());
        NotificationEvent notificationEvent = NotificationEvent.builder()
                .channel("EMAIL")
                .recipient(request.getEmail())
                .subject("Yêu cầu lấy lại mật khẩu")
                .body(
                        "<p>Xin chào, " + user.getUsername() + "!</p>"
                                + "<p>Chúng tôi nhận được yêu cầu lấy lại mật khẩu từ bạn.</p>"
                                + "<p>Đây là mã code xác thực lấy lại mật khẩu: " + code
                                + "<p>Nó sẽ hết hạn sau 5 phút.</p>"
                                + "<p>Nếu không phải yêu cầu của bạn xin vui lòng bỏ qua email này.</p>"
                )
                .build();
        kafkaTemplate.send("notification-delivery", notificationEvent);
    }

    public void verifyForgotPasswordCode(VerifyForgotPasswordCodeRequest request) {
        boolean ok = forgotPasswordOtpService.verifyOtp(request.getEmail(), request.getCode());
        if (!ok) {
            throw new AppException(ErrorCode.OTP_INVALID);
        }
    }

    public void resetPassword(ResetPasswordRequest request) {
        var user = userRepository.findByEmail(request.getEmail()).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));
        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);
    }

    public Page<AccountResponse> getAllUser(String keyword, int pageNum, int pageSize, String sortField, String sortDirection) {
        Pageable pageable = PageRequest.of(pageNum, pageSize, Sort.by(Sort.Direction.fromString(sortDirection), sortField));
        String userRole = PredefinedRole.USER_ROLE;
        Page<User> users = userRepository.findByRoles_NameAndUsernameContainingIgnoreCase(keyword, userRole, pageable);
        if (users.isEmpty()) {
            return Page.empty();
        }

        return users.map(user -> AccountResponse.builder()
                .id(user.getId())
                .username(user.getUsername())
                .email(user.getEmail())
                .emailVerified(user.isEmailVerified())
                .createAt(user.getCreatedAt())
                .build());
    }

    public void setPassword(SetPasswordRequest request) {
        User user = userRepository.findByEmail(request.getEmail()).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));
        user.setPassword(passwordEncoder.encode(request.getPassword()));
        userRepository.save(user);
    }

    public Integer countAllUser() {
        String userRole = PredefinedRole.USER_ROLE;
        return userRepository.countUsersByRole(userRole);
    }

    public List<AccountResponse> getListAllUser() {
        String userRole = PredefinedRole.USER_ROLE;
        List<User> users = userRepository.findByRoles_Name(userRole);
        return users.stream().map(user -> AccountResponse.builder()
                .id(user.getId())
                .username(user.getUsername())
                .email(user.getEmail())
                .emailVerified(user.isEmailVerified())
                .createAt(user.getCreatedAt())
                .build()).toList();
    }

    public AuthenticationResponse outboundAuthenticateMobile(OutboundAuthenticationMobileRequest request) {
        log.info("User Info {}", request);

        Set<Role> roles = new HashSet<>();
        roles.add(Role.builder().name(PredefinedRole.USER_ROLE).build());

        final AtomicBoolean userCreated = new AtomicBoolean(false);
        final AtomicBoolean profileCreated = new AtomicBoolean(false);

        // Onboard user
        var user = userRepository
                .findByEmail(request.getEmail())
                .orElseGet(() -> {
                    var u = userRepository.save(User.builder()
                            .username(request.getName())
                            .email(request.getEmail())
                            .createdAt(LocalDateTime.now())
                            .emailVerified(true)
                            .roles(roles)
                            .build());
                    userCreated.set(true);
                    return u;
                });

        var userProfile = userProfileRepository.findByEmail(user.getEmail())
                .orElseGet(() -> {
                    var up = userProfileRepository.save(UserProfile.builder()
                            .email(user.getEmail())
                            .username(user.getUsername())
                            .avatarUrl(request.getPhotoUrl())
                            .createdAt(LocalDateTime.now())
                            .userId(user)
                            .firstPlacementDone(false)
                            .build());
                    profileCreated.set(true);
                    return up;
                });

        NotificationEvent notificationEventSystem = NotificationEvent.builder()
                .channel("SYSTEM")
                .recipient(user.getId())
                .subject("Tạo tài khoản")
                .body("Người dùng " + user.getUsername() + " vừa tạo tài khoản!")
                .build();

        NotificationEvent notificationEventUser = NotificationEvent.builder()
                .channel("IN-APP")
                .recipient(user.getId())
                .subject("Chào mừng đến với Fluently!")
                .body("Xin chào " + user.getUsername() + "!\n"
                        + "Chào mừng bạn đã gia nhập cộng đồng Fluently!\n"
                        + "Từ bây giờ, bạn có thể bắt đầu hành trình học ngoại ngữ cùng AI, luyện nói, viết, nghe, đọc với sự hỗ trợ thông minh và cá nhân hóa.\n"
                        + "Hãy khám phá khóa học đầu tiên ngay hôm nay để trải nghiệm.\n"
                        + "Chúc bạn học tập hiệu quả,\n"
                        + "Đội ngũ Fluently"
                )
                .build();

        if (userCreated.get() && profileCreated.get()) {
            // Publish message to kafka
            kafkaTemplate.send("notification-system", notificationEventSystem);
            kafkaTemplate.send("notification-user", notificationEventUser);
        }

        LocalDate today = LocalDate.now();

        Integer streak = userProfile.getLearningStreak() == null ? 0 : userProfile.getLearningStreak();
        Integer longest = userProfile.getLongestStreak() == null ? 0 : userProfile.getLongestStreak();
        LocalDate last = userProfile.getLastStudyDate();

        if (last == null) {
            streak = 1;
            userProfile.setLastStudyDate(today);
        } else if (today.isEqual(last)) {
            // đã tính hôm nay rồi -> giữ nguyên
        } else if (today.isEqual(last.plusDays(1))) {
            streak = streak + 1;
            userProfile.setLastStudyDate(today);
        } else if (today.isAfter(last.plusDays(1))) {
            streak = 1;
            userProfile.setLastStudyDate(today);
        } else {
            // today < last -> bỏ qua
        }

        longest = Math.max(longest, streak);
        userProfile.setLearningStreak(streak);
        userProfile.setLongestStreak(longest);
        userProfile.setAccountStatus(AccountStatus.ACTIVE);

        userProfileRepository.save(userProfile);

        // Generate token
        var accessToken = generateToken(user, VALID_DURATION, false);
        var refreshToken = generateToken(user, REFRESHABLE_DURATION, true);

        try {
            var verifyToken = verifyToken(accessToken, true);
            var verifyRefreshToken = verifyToken(refreshToken, true);
            saveUserToken(user, verifyToken.getJWTClaimsSet().getJWTID(), TokenType.ACCESS);
            saveUserToken(user, verifyRefreshToken.getJWTClaimsSet().getJWTID(), TokenType.REFRESH);
        } catch (JOSEException | ParseException ignored) {
            throw new AppException(ErrorCode.UNAUTHENTICATED);
        }

        return AuthenticationResponse.builder().token(accessToken).refreshToken(refreshToken).expiryTime(new Date(Instant.now().plus(VALID_DURATION, ChronoUnit.SECONDS).toEpochMilli())).build();
    }
}
