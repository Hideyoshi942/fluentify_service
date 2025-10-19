package com.hideyoshi.identity.repository.auth;

import com.hideyoshi.identity.entity.auth.Role;
import com.hideyoshi.identity.entity.auth.User;
import feign.Param;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;
import java.util.Optional;
import java.util.Set;

public interface UserRepository extends JpaRepository<User, String> {

    Optional<User> findByUsername(String username);

    Optional<User> findByEmail(String email);

    @Query(
            value = "SELECT DISTINCT u.* FROM `user` u " +
                    "JOIN user_roles ur ON ur.user_id = u.id " +
                    "WHERE ur.roles_name = :userRole " +
                    "AND LOWER(u.username) LIKE LOWER(CONCAT('%', :keyword, '%'))",
            countQuery = "SELECT COUNT(DISTINCT u.id) FROM `user` u " +
                    "JOIN user_roles ur ON ur.user_id = u.id " +
                    "WHERE ur.roles_name = :userRole " +
                    "AND LOWER(u.username) LIKE LOWER(CONCAT('%', :keyword, '%'))",
            nativeQuery = true
    )
    Page<User> findByRoles_NameAndUsernameContainingIgnoreCase(@Param("keyword") String keyword, @Param("userRole") String userRole, Pageable pageable);

    @Query(
            value = """
        SELECT COUNT(DISTINCT u.id)
        FROM user u
        JOIN user_roles ur ON ur.user_id = u.id
        WHERE ur.roles_name = :userRole
        """,
            nativeQuery = true
    )
    Integer countUsersByRole(@Param("userRole") String userRole);

    boolean existsByEmail(String email);

    @Query(
            value = "SELECT DISTINCT u.* FROM `user` u " +
                    "JOIN user_roles ur ON ur.user_id = u.id " +
                    "WHERE ur.roles_name = :userRole",
            countQuery = "SELECT COUNT(DISTINCT u.id) FROM `user` u " +
                    "JOIN user_roles ur ON ur.user_id = u.id " +
                    "WHERE ur.roles_name = :userRole",
            nativeQuery = true
    )
    List<User> findByRoles_Name(String userRole);
}
