package com.hideyoshi.identity.repository.user;

import com.hideyoshi.identity.entity.user.UserProfile;
import feign.Param;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UserProfileRepository extends JpaRepository<UserProfile, String> {

    Optional<UserProfile> findByUserId_Id(@Param("userId") String userId);

    Optional<UserProfile> findByEmail(String email);

    Void deleteByUserId_Id(String userId);

    Integer countByAccountStatus(String active);
}
