package com.hideyoshi.course.repository;

import com.hideyoshi.course.dto.response.CourseThemeResponse;
import com.hideyoshi.course.entity.Course;
import feign.Param;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CourseRepository extends JpaRepository<Course, String> {
    Course findByTitle(String title);

    Page<Course> findByLevelIgnoreCase(String level, Pageable pageable);

    @Query("""
                SELECT c
                FROM Course c
                WHERE LOWER(c.title) LIKE LOWER(CONCAT('%', :keyword, '%'))
                   OR LOWER(c.level) LIKE LOWER(CONCAT('%', :keyword, '%'))
                   OR LOWER(c.theme) LIKE LOWER(CONCAT('%', :keyword, '%'))
            """)
    Page<Course> searchCourses(@Param("keyword") String keyword, Pageable pageable);

    @Query("""
                SELECT c
                FROM Course c
                WHERE c.published = true
                  AND c.level = :level
                  AND c.language = :targetLanguage
                  AND (
                        LOWER(c.title) LIKE LOWER(CONCAT('%', :keyword, '%'))
                     OR LOWER(c.level) LIKE LOWER(CONCAT('%', :keyword, '%'))
                     OR LOWER(c.theme) LIKE LOWER(CONCAT('%', :keyword, '%'))
                  )
            """)
    Page<Course> searchCoursesPublished(String keyword, String level, String targetLanguage, Pageable pageable);

    @Query("""
            SELECT c.theme, COUNT(c)
            FROM Course c
            WHERE c.theme IS NOT NULL AND c.published = true AND c.level = :level
            GROUP BY c.theme
            """)
    List<CourseThemeResponse> findAllThemeWithCount(String level);

    @Query("""
            SELECT c.theme, COUNT(c)
            FROM Course c
            WHERE c.theme IS NOT NULL
            GROUP BY c.theme
            """)
    List<CourseThemeResponse> findAllThemeWithCountForAdmin();

    @Query("""
                SELECT DISTINCT c 
                FROM Enrollment e
                JOIN e.course c
                WHERE e.status = 'IN_PROGRESS'
                AND e.user.id = :userId                            
                AND c.published = true
                AND c.level = :proficiencyLevel
                  AND c.language = :targetLanguage
                  AND (
                        LOWER(c.title) LIKE LOWER(CONCAT('%', :keyword, '%'))
                     OR LOWER(c.level) LIKE LOWER(CONCAT('%', :keyword, '%'))
                     OR LOWER(c.theme) LIKE LOWER(CONCAT('%', :keyword, '%'))
                  )
                GROUP BY c
                  ORDER BY MAX(e.enrolledAt) DESC
            """)
    Page<Course> searchCoursesInProgress(@Param("keyword") String keyword,
                                         @Param("userId") String userId,
                                         @Param("proficiencyLevel") String proficiencyLevel,
                                         @Param("targetLanguage") String targetLanguage,
                                         Pageable pageable);

    @Query("""
                SELECT DISTINCT c 
                FROM Enrollment e
                JOIN e.course c
                WHERE e.status = 'COMPLETED'
                AND e.user.id = :userId                            
                AND c.published = true
                AND c.level = :proficiencyLevel
                  AND c.language = :targetLanguage
                  AND (
                        LOWER(c.title) LIKE LOWER(CONCAT('%', :keyword, '%'))
                     OR LOWER(c.level) LIKE LOWER(CONCAT('%', :keyword, '%'))
                     OR LOWER(c.theme) LIKE LOWER(CONCAT('%', :keyword, '%'))
                  )
                GROUP BY c
                  ORDER BY MAX(e.enrolledAt) DESC
            """)
    Page<Course> searchCoursesCompleted(String keyword, String userId, String proficiencyLevel, String targetLanguage, Pageable pageable);

    @Query("""
              SELECT c
              FROM Course c
              LEFT JOIN Enrollment e ON e.course = c
              WHERE c.published = true
                AND c.level = :proficiencyLevel
                AND c.language = :targetLanguage
                AND (
                     :keyword IS NULL
                     OR LOWER(c.title) LIKE LOWER(CONCAT('%', :keyword, '%'))
                     OR LOWER(c.theme) LIKE LOWER(CONCAT('%', :keyword, '%'))
                    )
              GROUP BY c
              ORDER BY
                SUM(CASE WHEN e.status = 'COMPLETED' THEN 1 ELSE 0 END) DESC,
                COUNT(e) DESC,
                MAX(e.enrolledAt) DESC
            """)
    Page<Course> searchCoursesSuggest(String keyword, String proficiencyLevel, String targetLanguage, Pageable pageable);
}
