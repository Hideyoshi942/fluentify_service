package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.UserExerciseAttempt;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface UserExerciseAttemptRepository extends JpaRepository<UserExerciseAttempt, String> {
}

