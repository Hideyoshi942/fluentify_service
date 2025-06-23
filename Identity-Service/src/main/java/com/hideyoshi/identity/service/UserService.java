package com.hideyoshi.identity.service;

import com.hideyoshi.identity.constant.PredefinedRole;
import com.hideyoshi.identity.dto.request.UserCreationRequest;
import com.hideyoshi.identity.dto.response.UserResponse;
import com.hideyoshi.identity.entity.Role;
import com.hideyoshi.identity.entity.User;
import com.hideyoshi.identity.exception.AppException;
import com.hideyoshi.identity.exception.ErrorCode;
import com.hideyoshi.identity.mapper.UserMapper;
import com.hideyoshi.identity.repository.PermissionRepository;
import com.hideyoshi.identity.repository.RoleRepository;
import com.hideyoshi.identity.repository.UserRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.HashSet;

@Service
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
@Slf4j
public class UserService {
    UserRepository userRepository;
    RoleRepository roleRepository;
    PermissionRepository permissionRepository;
    UserMapper userMapper;
    PasswordEncoder passwordEncoder;

    KafkaTemplate<String, Object> kafkaTemplate;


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

        var userResponse = userMapper.toUserResponse(user);

        return userResponse;
    }

}
