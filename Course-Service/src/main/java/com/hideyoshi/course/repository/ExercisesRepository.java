package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.Exercises;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ExercisesRepository extends JpaRepository<Exercises, String> {
    Page<Exercises> findByTitleContainingIgnoreCase(String keyword, Pageable pageable);

    Optional<Exercises> findByTitle(String title);

    List<Exercises> findByLessons_Id(String lessonId);
}

