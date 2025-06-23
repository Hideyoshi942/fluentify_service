package com.hideyoshi.identity.repository;

import com.hideyoshi.identity.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserRepository extends JpaRepository<User, String> {
}
