package com.hideyoshi.identity.service;

import com.hideyoshi.identity.constant.TokenType;
import com.hideyoshi.identity.dto.request.AuthenticationRequest;
import com.hideyoshi.identity.dto.request.IntrospectRequest;
import com.hideyoshi.identity.dto.request.LogoutRequest;
import com.hideyoshi.identity.dto.request.RefreshRequest;
import com.hideyoshi.identity.dto.response.AuthenticationResponse;
import com.hideyoshi.identity.dto.response.IntrospectResponse;
import com.hideyoshi.identity.entity.InvalidatedToken;
import com.hideyoshi.identity.entity.Token;
import com.hideyoshi.identity.entity.User;
import com.hideyoshi.identity.exception.AppException;
import com.hideyoshi.identity.exception.ErrorCode;
import com.hideyoshi.identity.repository.InvalidatedTokenRepository;
import com.hideyoshi.identity.repository.TokenRepository;
import com.hideyoshi.identity.repository.UserRepository;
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
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.util.CollectionUtils;

import java.text.ParseException;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Date;
import java.util.StringJoiner;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Slf4j
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class AuthenticationService {
    UserRepository userRepository;
    InvalidatedTokenRepository invalidatedTokenRepository;
    TokenRepository tokenRepository;

    @NonFinal
    @Value("${jwt.signerKey}")
    protected String SIGNER_KEY;

    @NonFinal
    @Value("${jwt.valid-duration}")
    protected long VALID_DURATION;

    @NonFinal
    @Value("${jwt.refreshable-duration}")
    protected long REFRESHABLE_DURATION;

    PasswordEncoder passwordEncoder;

    private static final String ACCESS_TOKEN_TYPE = "access";
    private static final String REFRESH_TOKEN_TYPE = "refresh";

    public IntrospectResponse introspect(IntrospectRequest request)  {
        var token = request.getToken();
        boolean isValid = true;

        try {
            verifyToken(token, false);
        } catch (AppException | JOSEException | ParseException e) {
            isValid = false;
        }

        return IntrospectResponse.builder().valid(isValid).build();
    }

    public AuthenticationResponse authenticate(AuthenticationRequest request) {

        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        if (Boolean.FALSE.equals(user.isEmailVerified())) {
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

        try {
            var verifyToken = verifyToken(accessToken, true);
            var verifyRefreshToken = verifyToken(refreshToken, true);
            saveUserToken(user, verifyToken.getJWTClaimsSet().getJWTID(), TokenType.ACCESS);
            saveUserToken(user, verifyRefreshToken.getJWTClaimsSet().getJWTID(), TokenType.REFRESH);
        } catch (JOSEException e) {
            throw new RuntimeException(e);
        } catch (ParseException e) {
            throw new RuntimeException(e);
        }

        log.info("User [{}] authenticated successfully", user.getEmail());

        return AuthenticationResponse.builder()
                .token(accessToken)
                .refreshToken(refreshToken)
                .expiryTime(new Date(Instant.now().plus(VALID_DURATION, ChronoUnit.SECONDS).toEpochMilli()))
                .build();
    }

    public void logout(LogoutRequest request) throws ParseException, JOSEException {
        try {
            var signToken = verifyToken(request.getToken(), true);
            var signRefreshToken = verifyToken(request.getRefreshToken(), true);

            String jitToken = signToken.getJWTClaimsSet().getJWTID();
            Date expiryTimeToken = signToken.getJWTClaimsSet().getExpirationTime();
            String typeToken = signToken.getJWTClaimsSet().getClaim("type").toString();

            String jitRefreshToken = signRefreshToken.getJWTClaimsSet().getJWTID();
            Date expiryRefreshTimeToken = signRefreshToken.getJWTClaimsSet().getExpirationTime();
            String typeRefreshToken = signRefreshToken.getJWTClaimsSet().getClaim("type").toString();

            InvalidatedToken invalidatedToken =
                    InvalidatedToken.builder().id(jitToken).expiryTime(expiryTimeToken).type(typeToken).build();

            InvalidatedToken invalidatedRefreshToken =
                    InvalidatedToken.builder().id(jitRefreshToken).expiryTime(expiryRefreshTimeToken).type(typeRefreshToken).build();


            invalidatedTokenRepository.save(invalidatedToken);
            invalidatedTokenRepository.save(invalidatedRefreshToken);
        } catch (AppException exception) {
            log.info("Token already expired");
        }
    }

    public AuthenticationResponse refreshToken(RefreshRequest request) throws ParseException, JOSEException {

        // check refresh token
        var verifyRefreshToken = verifyToken(request.getRefreshToken(), true);
        if (verifyRefreshToken.getJWTClaimsSet().getExpirationTime().before(new Date())) {
            throw new AppException(ErrorCode.REFRESH_TOKEN_EXPIRED);
        }

        var signedJWT = verifyToken(request.getToken(), true);

        var jit = signedJWT.getJWTClaimsSet().getJWTID();
        var expiryTime = signedJWT.getJWTClaimsSet().getExpirationTime();
        var typeToken = signedJWT.getJWTClaimsSet().getClaim("type").toString();

        InvalidatedToken invalidatedToken =
                InvalidatedToken.builder().id(jit).expiryTime(expiryTime).type(typeToken).build();

        invalidatedTokenRepository.save(invalidatedToken);

        var email = signedJWT.getJWTClaimsSet().getSubject();

        var user =
                userRepository.findByEmail(email).orElseThrow(() -> new AppException(ErrorCode.UNAUTHENTICATED));

        var token = generateToken(user, VALID_DURATION, false);

        return AuthenticationResponse.builder().token(token).build();
    }

    private String generateToken(User user, long duration, boolean isRefresh) {
        JWSHeader header = new JWSHeader(JWSAlgorithm.HS512);

        JWTClaimsSet jwtClaimsSet = new JWTClaimsSet.Builder()
                .subject(user.getEmail())
                .issuer("hideyoshi.com")
                .issueTime(new Date())
                .expirationTime(new Date(
                        Instant.now().plus(duration, ChronoUnit.SECONDS).toEpochMilli()))
                .jwtID(UUID.randomUUID().toString())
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
            throw new RuntimeException(e);
        }
    }

    private String buildScope(User user) {
        StringJoiner stringJoiner = new StringJoiner(" ");

        if (!CollectionUtils.isEmpty(user.getRoles()))
            user.getRoles().forEach(role -> {
                stringJoiner.add("ROLE_" + role.getName());
                if (!CollectionUtils.isEmpty(role.getPermissions()))
                    role.getPermissions().forEach(permission -> stringJoiner.add(permission.getName()));
            });

        return stringJoiner.toString();
    }

    private SignedJWT verifyToken(String token, boolean isRefresh) throws JOSEException, ParseException {
        JWSVerifier verifier = new MACVerifier(SIGNER_KEY.getBytes());

        SignedJWT signedJWT = SignedJWT.parse(token);

        Date expiryTime = (isRefresh)
                ? new Date(signedJWT
                .getJWTClaimsSet()
                .getIssueTime()
                .toInstant()
                .plus(REFRESHABLE_DURATION, ChronoUnit.SECONDS)
                .toEpochMilli())
                : signedJWT.getJWTClaimsSet().getExpirationTime();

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

}
