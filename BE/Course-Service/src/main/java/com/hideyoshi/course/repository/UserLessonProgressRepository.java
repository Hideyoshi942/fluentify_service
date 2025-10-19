package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.UserLessonProgress;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface UserLessonProgressRepository extends JpaRepository<UserLessonProgress, String> {
    
    /**
     * Find progress by user ID
     */
    List<UserLessonProgress> findByUserId(String userId);
    
    /**
     * Find progress by lesson ID
     */
    List<UserLessonProgress> findByLessonId(String lessonId);
    
    /**
     * Find progress by user ID and lesson ID
     */
    Optional<UserLessonProgress> findByUserIdAndLessonId(String userId, String lessonId);
    
    /**
     * Find progress by status
     */
    List<UserLessonProgress> findByStatus(UserLessonProgress.Status status);
    
    /**
     * Find progress by user ID and status
     */
    List<UserLessonProgress> findByUserIdAndStatus(String userId, UserLessonProgress.Status status);
    
    /**
     * Find progress by lesson ID and status
     */
    List<UserLessonProgress> findByLessonIdAndStatus(String lessonId, UserLessonProgress.Status status);
    
    /**
     * Find progress by user ID with pagination
     */
    @Query("SELECT ulp FROM UserLessonProgress ulp WHERE ulp.user.id = :userId")
    Page<UserLessonProgress> findByUserIdPaginated(@Param("userId") String userId, Pageable pageable);
    
    /**
     * Find progress by lesson ID with pagination
     */
    @Query("SELECT ulp FROM UserLessonProgress ulp WHERE ulp.lesson.id = :lessonId")
    Page<UserLessonProgress> findByLessonIdPaginated(@Param("lessonId") String lessonId, Pageable pageable);
    
    /**
     * Find progress by user ID and status with pagination
     */
    @Query("SELECT ulp FROM UserLessonProgress ulp WHERE ulp.user.id = :userId AND ulp.status = :status")
    Page<UserLessonProgress> findByUserIdAndStatusPaginated(
            @Param("userId") String userId, 
            @Param("status") UserLessonProgress.Status status, 
            Pageable pageable);
    
    /**
     * Count progress by user ID
     */
    long countByUserId(String userId);
    
    /**
     * Count progress by lesson ID
     */
    long countByLessonId(String lessonId);
    
    /**
     * Count progress by user ID and status
     */
    long countByUserIdAndStatus(String userId, UserLessonProgress.Status status);
    
    /**
     * Count progress by lesson ID and status
     */
    long countByLessonIdAndStatus(String lessonId, UserLessonProgress.Status status);
    
    /**
     * Find progress by last access time range
     */
    @Query("SELECT ulp FROM UserLessonProgress ulp WHERE ulp.lastAccessAt BETWEEN :startTime AND :endTime")
    List<UserLessonProgress> findByLastAccessTimeRange(
            @Param("startTime") LocalDateTime startTime, 
            @Param("endTime") LocalDateTime endTime);
    
    /**
     * Find progress by user ID and last access time range
     */
    @Query("SELECT ulp FROM UserLessonProgress ulp WHERE ulp.user.id = :userId AND ulp.lastAccessAt BETWEEN :startTime AND :endTime")
    List<UserLessonProgress> findByUserIdAndLastAccessTimeRange(
            @Param("userId") String userId, 
            @Param("startTime") LocalDateTime startTime, 
            @Param("endTime") LocalDateTime endTime);
    
    /**
     * Find completed progress by user ID
     */
    @Query("SELECT ulp FROM UserLessonProgress ulp WHERE ulp.user.id = :userId AND ulp.status = 'COMPLETED'")
    List<UserLessonProgress> findCompletedByUserId(@Param("userId") String userId);
    
    /**
     * Find in-progress by user ID
     */
    @Query("SELECT ulp FROM UserLessonProgress ulp WHERE ulp.user.id = :userId AND ulp.status = 'IN_PROGRESS'")
    List<UserLessonProgress> findInProgressByUserId(@Param("userId") String userId);
    
    /**
     * Find not started by user ID
     */
    @Query("SELECT ulp FROM UserLessonProgress ulp WHERE ulp.user.id = :userId AND ulp.status = 'NOT_STARTED'")
    List<UserLessonProgress> findNotStartedByUserId(@Param("userId") String userId);
    
}

