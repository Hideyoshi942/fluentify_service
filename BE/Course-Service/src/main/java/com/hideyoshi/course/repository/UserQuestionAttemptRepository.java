package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.UserQuestionAttempt;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UserQuestionAttemptRepository extends JpaRepository<UserQuestionAttempt, String> {
    Optional<UserQuestionAttempt> findByAttempt_Id(String attemptId);
}

