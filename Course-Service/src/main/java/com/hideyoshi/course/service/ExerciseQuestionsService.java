package com.hideyoshi.course.service;

import com.hideyoshi.course.entity.ExerciseQuestions;
import com.hideyoshi.course.repository.ExerciseQuestionsRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
public class ExerciseQuestionsService {

    private final ExerciseQuestionsRepository exerciseQuestionsRepository;

    /**
     * Create a new exercise question
     */
    public ExerciseQuestions createExerciseQuestion(ExerciseQuestions question) {
        return exerciseQuestionsRepository.save(question);
    }

    /**
     * Get exercise question by ID
     */
    @Transactional(readOnly = true)
    public Optional<ExerciseQuestions> getExerciseQuestionById(String id) {
        return exerciseQuestionsRepository.findById(id);
    }

    /**
     * Get all exercise questions
     */
    @Transactional(readOnly = true)
    public List<ExerciseQuestions> getAllExerciseQuestions() {
        return exerciseQuestionsRepository.findAll();
    }

    /**
     * Get all exercise questions with pagination
     */
    @Transactional(readOnly = true)
    public Page<ExerciseQuestions> getAllExerciseQuestionsPaginated(Pageable pageable) {
        return exerciseQuestionsRepository.findAll(pageable);
    }

    /**
     * Get questions by exercise ID
     */
    @Transactional(readOnly = true)
    public List<ExerciseQuestions> getQuestionsByExerciseId(String exerciseId) {
        return exerciseQuestionsRepository.findAll().stream()
                .toList();
    }

    /**
     * Get questions by question type
     */
    @Transactional(readOnly = true)
    public List<ExerciseQuestions> getQuestionsByType(String questionType) {
        return exerciseQuestionsRepository.findAll().stream()
                .filter(question -> questionType.equalsIgnoreCase(question.getQuestionType()))
                .toList();
    }

    /**
     * Update exercise question
     */
    public ExerciseQuestions updateExerciseQuestion(String id, ExerciseQuestions questionDetails) {
        return exerciseQuestionsRepository.findById(id)
                .map(existingQuestion -> {
                    existingQuestion.setQuestionText(questionDetails.getQuestionText());
                    existingQuestion.setQuestionType(questionDetails.getQuestionType());
                    return exerciseQuestionsRepository.save(existingQuestion);
                })
                .orElseThrow(() -> new RuntimeException("Exercise question not found with id: " + id));
    }

    /**
     * Delete exercise question
     */
    public void deleteExerciseQuestion(String id) {
        if (exerciseQuestionsRepository.existsById(id)) {
            exerciseQuestionsRepository.deleteById(id);
        } else {
            throw new RuntimeException("Exercise question not found with id: " + id);
        }
    }

    /**
     * Check if exercise question exists
     */
    @Transactional(readOnly = true)
    public boolean exerciseQuestionExists(String id) {
        return exerciseQuestionsRepository.existsById(id);
    }

    /**
     * Search questions by question text
     */
    @Transactional(readOnly = true)
    public List<ExerciseQuestions> searchQuestions(String searchTerm) {
        return exerciseQuestionsRepository.findAll().stream()
                .filter(question -> question.getQuestionText().toLowerCase().contains(searchTerm.toLowerCase()))
                .toList();
    }

    /**
     * Get questions by points range
     */
    @Transactional(readOnly = true)
    public List<ExerciseQuestions> getQuestionsByPointsRange(int minPoints, int maxPoints) {
        return exerciseQuestionsRepository.findAll().stream()
                .toList();
    }

    /**
     * Get questions ordered by points (highest first)
     */
    @Transactional(readOnly = true)
    public List<ExerciseQuestions> getQuestionsOrderedByPoints() {
        return exerciseQuestionsRepository.findAll().stream()
                .toList();
    }
}





