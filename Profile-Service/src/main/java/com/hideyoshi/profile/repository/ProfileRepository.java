package com.hideyoshi.profile.repository;

import com.hideyoshi.profile.entity.UserProfile;
import org.springframework.data.neo4j.repository.Neo4jRepository;

import java.util.Optional;

public interface ProfileRepository extends Neo4jRepository<UserProfile, String> {
    Optional<UserProfile> findByUserId(String userId);

}
