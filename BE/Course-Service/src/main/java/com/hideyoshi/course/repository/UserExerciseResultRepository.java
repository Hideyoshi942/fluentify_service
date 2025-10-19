package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.UserExerciseResult;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserExerciseResultRepository extends JpaRepository<UserExerciseResult, String> {
    Optional<UserExerciseResult> findByLastAttempt_Id(String lastAttemptId);

    List<UserExerciseResult> findByUser_Id(String userId);
}

