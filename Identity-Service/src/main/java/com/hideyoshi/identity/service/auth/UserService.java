package com.hideyoshi.identity.service.auth;

import com.hideyoshi.event.dto.NotificationEvent;
import com.hideyoshi.identity.constant.PredefinedRole;
import com.hideyoshi.identity.dto.request.auth.PasswordCreationRequest;
import com.hideyoshi.identity.dto.request.auth.UserCreationRequest;
import com.hideyoshi.identity.dto.request.auth.UserUpdateRequest;
import com.hideyoshi.identity.dto.request.user.ChangePasswordRequest;
import com.hideyoshi.identity.dto.response.auth.IntrospectResponse;
import com.hideyoshi.identity.dto.response.auth.UserResponse;
import com.hideyoshi.identity.entity.auth.Role;
import com.hideyoshi.identity.entity.auth.User;
import com.hideyoshi.identity.exception.AppException;
import com.hideyoshi.identity.exception.ErrorCode;
import com.hideyoshi.identity.mapper.auth.UserMapper;
import com.hideyoshi.identity.mapper.user.UserProfileMapper;
import com.hideyoshi.identity.repository.auth.RoleRepository;
import com.hideyoshi.identity.repository.auth.UserRepository;
import com.hideyoshi.identity.repository.user.UserProfileRepository;
import jakarta.validation.Valid;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.HashSet;
import java.util.List;

@Service
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
@Slf4j
public class UserService {
    UserRepository userRepository;
    RoleRepository roleRepository;
    UserProfileRepository userProfileRepository;

    UserMapper userMapper;
    PasswordEncoder passwordEncoder;

    UserProfileMapper userProfileMapper;

    AuthenticationService authenticationService;

    KafkaTemplate<String, Object> kafkaTemplate;

    public IntrospectResponse isValidPassword() {
        var context = SecurityContextHolder.getContext();
        String email = context.getAuthentication().getName();
        User user = userRepository.findByEmail(email).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));
        boolean isValid = StringUtils.hasText(user.getPassword());
        return IntrospectResponse.builder().valid(isValid).build();
    }

    public void createPassword(PasswordCreationRequest request) {
        var context = SecurityContextHolder.getContext();
        String email = context.getAuthentication().getName();

        User user = userRepository.findByEmail(email).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        if (StringUtils.hasText(user.getPassword())) throw new AppException(ErrorCode.PASSWORD_EXISTED);

        user.setPassword(passwordEncoder.encode(request.getPassword()));
        userRepository.save(user);
    }

    public UserResponse createUser(UserCreationRequest request) {
        User user = userMapper.toUser(request);
        user.setPassword(passwordEncoder.encode(request.getPassword()));
        HashSet<Role> roles = new HashSet<>();

        roleRepository.findById(PredefinedRole.USER_ROLE).ifPresent(roles::add);

        user.setRoles(roles);
        user.setEmailVerified(false);

        try {
            user = userRepository.save(user);
        } catch (DataIntegrityViolationException exception) {
            throw new AppException(ErrorCode.USER_EXISTED);
        }

        var profileRequest = userProfileMapper.userCreationRequestToUserProfileRequest(request);
        profileRequest.setUserId(user);

        var userProfile = userProfileMapper.userProfileRequestToUserProfile(profileRequest);

        var profile = userProfileRepository.save(userProfile);

        var tokenEmail = authenticationService.generateTokenEmail(user);

        String verifyLink = "http://localhost:8888/api/v1/identity/auth/registration/verify?tokenEmail=" + tokenEmail;

        NotificationEvent notificationEvent = NotificationEvent.builder()
                .channel("EMAIL")
                .recipient(request.getEmail())
                .subject("Chào mừng đến với Fluently")
                .body(
                        "<p>Xin chào, " + request.getUsername() + "!</p>"
                        + "<p>Chúng tôi rất vui vì bạn đã tham gia với chương trình hoạt động tập học với Fluently.</p>"
                        + "<p>Trước khi bắt đầu học tập, vui lòng xác thực email bằng cách bấm vào liên kết sau: "
                        + "<a href='" + verifyLink + "'>Xác nhận email</a></p>"
                        + "<p>Liên kết sẽ hết hạn sau 3 giờ.</p>"
                )
                .build();

        // Publish message to kafka
        kafkaTemplate.send("notification-delivery", notificationEvent);

        var userCreationReponse = userMapper.toUserResponse(user);
        userCreationReponse.setId(profile.getId());

        return userCreationReponse;
    }

    public UserResponse getMyInfo() {
        var context = SecurityContextHolder.getContext();
        String name = context.getAuthentication().getName();

        User user = userRepository.findByUsername(name).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        var userResponse = userMapper.toUserResponse(user);
        userResponse.setNoPassword(!StringUtils.hasText(user.getPassword()));

        return userMapper.toUserResponse(user);
    }

    @PreAuthorize("hasRole('ADMIN')")
    public UserResponse updateUser(String userId, UserUpdateRequest request) {
        User user = userRepository.findById(userId).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        userMapper.updateUser(user, request);
        user.setPassword(passwordEncoder.encode(request.getPassword()));

        return userMapper.toUserResponse(userRepository.save(user));
    }

    @PreAuthorize("hasRole('ADMIN')")
    public void deleteUser(String userId) {
        userRepository.deleteById(userId);
    }

    @PreAuthorize("hasRole('ADMIN')")
    public List<UserResponse> getUsers() {
        log.info("In method get Users");
        return userRepository.findAll().stream().map(userMapper::toUserResponse).toList();
    }

    @PreAuthorize("hasRole('ADMIN')")
    public UserResponse getUser(String id) {
        return userMapper.toUserResponse(
                userRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED)));
    }

    public void changePassword(ChangePasswordRequest request) {
        var context = SecurityContextHolder.getContext();
        String email = context.getAuthentication().getName();
        User user = userRepository.findByEmail(email).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));
        if (!passwordEncoder.matches(request.getCurrentPassword(), user.getPassword())) {
            throw new AppException(ErrorCode.WRONG_PASSWORD);
        }
        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);
    }
}
