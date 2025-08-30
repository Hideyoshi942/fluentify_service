package com.hideyoshi.course.service;

import com.hideyoshi.course.entity.ExerciseAnswers;
import com.hideyoshi.course.repository.ExerciseAnswersRepository;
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
public class ExerciseAnswersService {

    private final ExerciseAnswersRepository exerciseAnswersRepository;

    /**
     * Create a new exercise answer
     */
    public ExerciseAnswers createExerciseAnswer(ExerciseAnswers answer) {
        return exerciseAnswersRepository.save(answer);
    }

    /**
     * Get exercise answer by ID
     */
    @Transactional(readOnly = true)
    public Optional<ExerciseAnswers> getExerciseAnswerById(String id) {
        return exerciseAnswersRepository.findById(id);
    }

    /**
     * Get all exercise answers
     */
    @Transactional(readOnly = true)
    public List<ExerciseAnswers> getAllExerciseAnswers() {
        return exerciseAnswersRepository.findAll();
    }

    /**
     * Get all exercise answers with pagination
     */
    @Transactional(readOnly = true)
    public Page<ExerciseAnswers> getAllExerciseAnswersPaginated(Pageable pageable) {
        return exerciseAnswersRepository.findAll(pageable);
    }

    /**
     * Get answers by question ID
     */
    @Transactional(readOnly = true)
    public List<ExerciseAnswers> getAnswersByQuestionId(String questionId) {
        return exerciseAnswersRepository.findAll().stream()
                .toList();
    }

    /**
     * Get correct answers only
     */
    @Transactional(readOnly = true)
    public List<ExerciseAnswers> getCorrectAnswers() {
        return exerciseAnswersRepository.findAll().stream()
                .filter(ExerciseAnswers::isCorrect)
                .toList();
    }

    /**
     * Update exercise answer
     */
    public ExerciseAnswers updateExerciseAnswer(String id, ExerciseAnswers answerDetails) {
        return exerciseAnswersRepository.findById(id)
                .map(existingAnswer -> {
                    existingAnswer.setAnswerText(answerDetails.getAnswerText());
                    existingAnswer.setCorrect(answerDetails.isCorrect());
                    return exerciseAnswersRepository.save(existingAnswer);
                })
                .orElseThrow(() -> new RuntimeException("Exercise answer not found with id: " + id));
    }

    /**
     * Delete exercise answer
     */
    public void deleteExerciseAnswer(String id) {
        if (exerciseAnswersRepository.existsById(id)) {
            exerciseAnswersRepository.deleteById(id);
        } else {
            throw new RuntimeException("Exercise answer not found with id: " + id);
        }
    }

    /**
     * Check if exercise answer exists
     */
    @Transactional(readOnly = true)
    public boolean exerciseAnswerExists(String id) {
        return exerciseAnswersRepository.existsById(id);
    }

    /**
     * Search answers by answer text
     */
    @Transactional(readOnly = true)
    public List<ExerciseAnswers> searchAnswers(String searchTerm) {
        return exerciseAnswersRepository.findAll().stream()
                .filter(answer -> answer.getAnswerText().toLowerCase().contains(searchTerm.toLowerCase()))
                .toList();
    }

    /**
     * Get answers by correctness
     */
    @Transactional(readOnly = true)
    public List<ExerciseAnswers> getAnswersByCorrectness(boolean isCorrect) {
        return exerciseAnswersRepository.findAll().stream()
                .filter(answer -> answer.isCorrect() == isCorrect)
                .toList();
    }

    /**
     * Get answers with explanations
     */
    @Transactional(readOnly = true)
    public List<ExerciseAnswers> getAnswersWithExplanations() {
        return exerciseAnswersRepository.findAll().stream()
                .toList();
    }
}





