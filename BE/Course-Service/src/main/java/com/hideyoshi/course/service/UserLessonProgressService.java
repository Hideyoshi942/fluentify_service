package com.hideyoshi.course.service;

import com.hideyoshi.course.entity.Lesson;
import com.hideyoshi.course.entity.UserLessonProgress;
import com.hideyoshi.course.repository.UserLessonProgressRepository;
import com.hideyoshi.course.dto.request.UserLessonProgressCreationRequest;
import com.hideyoshi.course.dto.response.UserLessonProgressResponse;
import com.hideyoshi.course.entity.User;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
public class UserLessonProgressService {

    private final UserLessonProgressRepository userLessonProgressRepository;

    /**
     * Create or update user lesson progress
     */
    public UserLessonProgressResponse createProgress(UserLessonProgressCreationRequest request) {
        var userId = SecurityContextHolder.getContext().getAuthentication().getName();
        var lessonId = request.getLessonId();

        Optional<UserLessonProgress> existingProgress = userLessonProgressRepository
                .findByUserIdAndLessonId(userId, lessonId);

        UserLessonProgress progress;
        progress = existingProgress.orElseGet(() -> createNewProgress(User.builder().id(userId).build(), Lesson.builder().id(lessonId).build()));

        UserLessonProgress savedProgress = userLessonProgressRepository.save(progress);
        return mapToResponse(savedProgress);
    }

    /**
     * Delete progress
     */
    public void deleteProgress(String id) {
        log.info("Deleting progress with id: {}", id);
        userLessonProgressRepository.deleteById(id);
    }

    /**
     * Map entity to response DTO
     */
    private UserLessonProgressResponse mapToResponse(UserLessonProgress progress) {
        return UserLessonProgressResponse.builder()
                .id(progress.getId())
                .userId(progress.getUser().getId())
                .lessonId(progress.getLesson().getId())
                .status(progress.getStatus().name())
                .startedAt(progress.getLastAccessAt()) // Using lastAccessAt as startedAt for now
                .lastAccessedAt(progress.getLastAccessAt())
                .completedAt(progress.getCompletedAt())
                .build();
    }

    /**
     * Create new progress (helper method)
     */
    private UserLessonProgress createNewProgress(User user, Lesson lesson) {
        return UserLessonProgress.builder()
                .user(user)
                .lesson(lesson)
                .status(UserLessonProgress.Status.IN_PROGRESS)
                .createdAt(LocalDateTime.now())
                .lastAccessAt(LocalDateTime.now())
                .build();
    }

    /**
     * Update progress fields (helper method)
     */
    private void updateProgressFields(UserLessonProgress progress) {
        progress.setStatus(UserLessonProgress.Status.COMPLETED);
        progress.setLastAccessAt(LocalDateTime.now());
        progress.setCompletedAt(LocalDateTime.now());
    }

    public UserLessonProgressResponse completeLesson(UserLessonProgressCreationRequest request) {
        var userId = SecurityContextHolder.getContext().getAuthentication().getName();
        var lessonId = request.getLessonId();

        Optional<UserLessonProgress> existingProgress = userLessonProgressRepository
                .findByUserIdAndLessonId(userId, lessonId);

        UserLessonProgress progress;
        if (existingProgress.isPresent()) {
            progress = existingProgress.get();
            updateProgressFields(progress);
        } else {
            progress = createNewProgress(User.builder().id(userId).build(), Lesson.builder().id(lessonId).build());
        }

        UserLessonProgress savedProgress = userLessonProgressRepository.save(progress);
        return mapToResponse(savedProgress);
    }

    public UserLessonProgressResponse getUserProgressStatistics(String lessonId) {
        var userId = SecurityContextHolder.getContext().getAuthentication().getName();
        Optional<UserLessonProgress> progress = userLessonProgressRepository.findByUserIdAndLessonId(userId, lessonId);
        return progress.map(this::mapToResponse).orElse(createProgress(UserLessonProgressCreationRequest.builder().lessonId(lessonId).build()));
    }
}









