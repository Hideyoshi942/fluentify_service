package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.ExerciseAnswers;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface ExerciseAnswersRepository extends JpaRepository<ExerciseAnswers, String> {
}
