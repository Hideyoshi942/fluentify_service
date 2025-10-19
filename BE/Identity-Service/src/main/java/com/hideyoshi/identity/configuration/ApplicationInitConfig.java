package com.hideyoshi.identity.configuration;

import com.hideyoshi.identity.constant.PredefinedRole;
import com.hideyoshi.identity.entity.auth.Role;
import com.hideyoshi.identity.entity.auth.User;
import com.hideyoshi.identity.entity.user.UserProfile;
import com.hideyoshi.identity.repository.auth.RoleRepository;
import com.hideyoshi.identity.repository.auth.UserRepository;
import com.hideyoshi.identity.repository.user.UserProfileRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.experimental.NonFinal;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.util.HashSet;

@Configuration
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
@Slf4j
public class ApplicationInitConfig {

    PasswordEncoder passwordEncoder;

    @NonFinal
    static final String ADMIN_USERNAME = "admin@admin.com";

    @NonFinal
    static final String ADMIN_PASSWORD = "admin1234";

    @NonFinal
    static final String USER_USERNAME = "user@user.com";

    @NonFinal
    static final String USER_PASSWORD = "user1234";

    @Bean
    @ConditionalOnProperty(
            prefix = "spring",
            value = "datasource.driverClassName",
            havingValue = "com.mysql.cj.jdbc.Driver"
    )
    ApplicationRunner applicationRunner(UserRepository userRepository, RoleRepository roleRepository, UserProfileRepository userProfileRepository) {
        log.info("Initializing application......");
        return args -> {
            if (userRepository.findByUsername(ADMIN_USERNAME).isEmpty()) {
                Role adminRole = roleRepository.save(Role.builder()
                        .name(PredefinedRole.ADMIN_ROLE)
                        .description("Admin role")
                        .build());

                var roles = new HashSet<Role>();
                roles.add(adminRole);

                User user = User.builder()
                        .email(ADMIN_USERNAME)
                        .emailVerified(true)
                        .username(ADMIN_USERNAME)
                        .password(passwordEncoder.encode(ADMIN_PASSWORD))
                        .roles(roles)
                        .build();

                UserProfile userProfile = UserProfile.builder()
                        .email(ADMIN_USERNAME)
                        .username(ADMIN_USERNAME)
                        .userId(user)
                        .build();

                userRepository.save(user);
                userProfileRepository.save(userProfile);
                log.warn("admin user has been created with default password: admin, please change it");
            }

            if (userRepository.findByUsername(USER_USERNAME).isEmpty()) {
                Role userRole = roleRepository.save(Role.builder()
                        .name(PredefinedRole.USER_ROLE)
                        .description("User role")
                        .build());

                var roles = new HashSet<Role>();
                roles.add(userRole);

                User user = User.builder()
                        .email(USER_USERNAME)
                        .emailVerified(true)
                        .username(USER_USERNAME)
                        .password(passwordEncoder.encode(USER_PASSWORD))
                        .roles(roles)
                        .build();

                UserProfile userProfile = UserProfile.builder()
                        .email(USER_USERNAME)
                        .username(USER_USERNAME)
                        .userId(user)
                        .build();

                userRepository.save(user);
                userProfileRepository.save(userProfile);
                log.warn("user has been created with default password: user, please change it");
            }
        };
    }
}
