package com.hideyoshi.course.service;

import com.hideyoshi.course.dto.request.ExerciseRequest;
import com.hideyoshi.course.dto.request.ExerciseUpdateRequest;
import com.hideyoshi.course.dto.response.ExerciseResponse;
import com.hideyoshi.course.entity.Exercises;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.ExercisesMapper;
import com.hideyoshi.course.repository.ExercisesRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.CollectionUtils;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)

public class ExercisesService {

    ExercisesRepository exercisesRepository;
    ExercisesMapper exercisesMapper;

    /**
     * Create a new exercise
     */
    public ExerciseResponse createExercise(ExerciseRequest exerciseRequest) {
        exercisesRepository.findByTitle(exerciseRequest.getTitle()).orElseThrow(() -> new AppException(ErrorCode.EXERCISE_ALREADY_EXISTS));
        Exercises exercise = exercisesMapper.toExercise(exerciseRequest);
        return exercisesMapper.toExerciseResponse(exercisesRepository.save(exercise));
    }

    /**
     * Get exercise by ID
     */
    @Transactional(readOnly = true)
    public ExerciseResponse getExerciseById(String id) {
        Exercises exercise = exercisesRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.EXERCISE_NOT_FOUND));
        return exercisesMapper.toExerciseResponse(exercise);
    }

    /**
     * Get all exercises
     */
    @Transactional(readOnly = true)
    public Page<ExerciseResponse> getAllExercises(String keyword, int pageNum, int pageSize, String sortField, String sortDirection) {
        Pageable pageable = PageRequest.of(pageNum, pageSize, Sort.by(Sort.Direction.fromString(sortDirection), sortField));

        Page<Exercises> exercises = exercisesRepository.findByTitleContainingIgnoreCase(keyword, pageable);

        return exercises.map(
                exercisesMapper::toExerciseResponse
        );
    }

    /**
     * Get all exercises with pagination
     */
    @Transactional(readOnly = true)
    public Page<Exercises> getAllExercisesPaginated(Pageable pageable) {
        return exercisesRepository.findAll(pageable);
    }

    /**
     * Get exercises by lesson ID
     */
    @Transactional(readOnly = true)
    public List<ExerciseResponse> getExercisesByLessonId(String lessonId) {
        List<Exercises> exercises = exercisesRepository.findByLessons_Id(lessonId);
        if (CollectionUtils.isEmpty(exercises)) {
            throw new AppException(ErrorCode.EXERCISE_NOT_FOUND);
        }

        return exercises.stream().map(exercisesMapper::toExerciseResponse).toList();
    }

    /**
     * Update exercise
     */
    public ExerciseResponse updateExercise(String id, ExerciseUpdateRequest exerciseUpdateRequest) {
        Exercises exercise = exercisesRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.EXERCISE_NOT_FOUND));

        exercisesMapper.exerciseUpdateRequestToExercise(exerciseUpdateRequest, exercise);

        return exercisesMapper.toExerciseResponse(exercisesRepository.save(exercise));
    }

    /**
     * Delete exercise
     */
    public void deleteExercise(String id) {
        if (exercisesRepository.existsById(id)) {
            exercisesRepository.deleteById(id);
        } else {
            throw new RuntimeException("Exercise not found with id: " + id);
        }
    }

    /**
     * Check if exercise exists
     */
    @Transactional(readOnly = true)
    public boolean exerciseExists(String id) {
        return exercisesRepository.existsById(id);
    }

    /**
     * Search exercises by title or description
     */
    @Transactional(readOnly = true)
    public List<Exercises> searchExercises(String searchTerm) {
        return exercisesRepository.findAll().stream()
                .filter(exercise -> exercise.getTitle().toLowerCase().contains(searchTerm.toLowerCase()) ||
                        (exercise.getDescription() != null && exercise.getDescription().toLowerCase().contains(searchTerm.toLowerCase())))
                .toList();
    }

    /**
     * Get exercises by time limit range
     */
    @Transactional(readOnly = true)
    public List<Exercises> getExercisesByTimeLimitRange(int minTimeLimit, int maxTimeLimit) {
        return exercisesRepository.findAll().stream()
                .toList();
    }

    /**
     * Get exercises by max attempts
     */
    @Transactional(readOnly = true)
    public List<Exercises> getExercisesByMaxAttempts(int maxAttempts) {
        return exercisesRepository.findAll().stream()
                .toList();
    }
}





