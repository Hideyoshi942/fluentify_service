package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.UserExerciseAttempt;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UserExerciseAttemptRepository extends JpaRepository<UserExerciseAttempt, String> {
    Optional<UserExerciseAttempt> findByExercise_Id(String exerciseId);

    Optional<UserExerciseAttempt> findByUser_IdAndExercise_Id(String userId, String exerciseId);
}

