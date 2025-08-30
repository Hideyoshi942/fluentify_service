package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.UserExerciseResults;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface UserExerciseResultsRepository extends JpaRepository<UserExerciseResults, String> {
}

