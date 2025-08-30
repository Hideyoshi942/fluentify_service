package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.Courses;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface CoursesRepository extends JpaRepository<Courses, String> {
    Courses findByTitle(String title);
    Page<Courses> findByLevelIgnoreCase(String level, Pageable pageable);
}
