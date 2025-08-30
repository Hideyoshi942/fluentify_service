package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.UserQuestionAttempt;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface UserQuestionAttemptRepository extends JpaRepository<UserQuestionAttempt, String> {
}

