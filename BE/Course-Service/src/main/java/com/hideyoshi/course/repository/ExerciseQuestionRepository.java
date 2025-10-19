package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.ExerciseQuestion;
import feign.Param;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ExerciseQuestionRepository extends JpaRepository<ExerciseQuestion, String> {
    boolean existsByQuestionText(String questionText);

    List<ExerciseQuestion> findByExercise_Id(String exerciseId);

    boolean existsByExerciseIdAndQuestionTextIgnoreCase(String id, String trim);

    @Query("select coalesce(max(q.orderIndex),0) from ExerciseQuestion q where q.exercise.id = :exerciseId")
    Optional<Integer> findMaxOrderIndexByExerciseId(@Param("exerciseId") String exerciseId);

    boolean existsByExerciseIdAndQuestionTextIgnoreCaseAndIdNot(String id, String newText, String id1);

    List<ExerciseQuestion> findByExerciseIdOrderByOrderIndexAsc(String exerciseId);
}

