package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.ExerciseAnswer;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ExerciseAnswerRepository extends JpaRepository<ExerciseAnswer, String> {
    List<ExerciseAnswer> findByQuestion_Id(String exerciseQuestionId);
}
