package com.hideyoshi.identity.repository;

import com.hideyoshi.identity.entity.Token;
import com.hideyoshi.identity.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface TokenRepository extends JpaRepository<Token, String> {
    @Query("SELECT t FROM Token t WHERE t.user = :user AND (t.expired = false AND t.revoked = false)")
    List<Token> findAllValidTokensByUser(@Param("user") User user);

    boolean existsByToken(String token);

    Token findByToken(String token);
}
