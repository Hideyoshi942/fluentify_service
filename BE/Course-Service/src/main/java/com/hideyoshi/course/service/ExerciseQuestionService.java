package com.hideyoshi.course.service;

import com.hideyoshi.course.constant.QuestionType;
import com.hideyoshi.course.dto.request.ExerciseQuestionCreateRequest;
import com.hideyoshi.course.dto.request.ExerciseQuestionUpdateRequest;
import com.hideyoshi.course.dto.response.ExerciseQuestionResponse;
import com.hideyoshi.course.entity.Exercise;
import com.hideyoshi.course.entity.ExerciseAnswer;
import com.hideyoshi.course.entity.ExerciseQuestion;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.ExerciseQuestionsMapper;
import com.hideyoshi.course.repository.ExerciseQuestionRepository;
import com.hideyoshi.course.repository.ExerciseRepository;
import com.hideyoshi.course.utils.File.FileService;
import jakarta.validation.Valid;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.lang3.StringUtils;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.usermodel.WorkbookFactory;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.function.BiFunction;
import java.util.function.Function;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class ExerciseQuestionService {

    ExerciseQuestionRepository exerciseQuestionRepository;
    ExerciseQuestionsMapper exercisesQuestionsMapper;
    ExerciseRepository exerciseRepository;
    private final FileService fileService;

    /**
     * Create a new exercise question
     */
    @Transactional
    public ExerciseQuestionResponse createExerciseQuestion(ExerciseQuestionCreateRequest req) throws IOException {
        // 1) Tìm exercise (FK bắt buộc)
        Exercise exercise = exerciseRepository.findById(req.getExerciseId())
                .orElseThrow(() -> new AppException(ErrorCode.EXERCISE_NOT_FOUND));

        // 2) Kiểm tra duplicate questionText trong cùng exercise
        boolean exists = exerciseQuestionRepository
                .existsByExerciseIdAndQuestionTextIgnoreCase(exercise.getId(), req.getQuestionText().trim());
        if (exists) {
            throw new AppException(ErrorCode.QUESTION_ALREADY_EXISTS);
        }

        // 3) Map request -> entity
        ExerciseQuestion question = exercisesQuestionsMapper.toExerciseQuestions(req);
        question.setExercise(exercise);

        // Nếu chưa có orderIndex, gán theo max+1
        if (question.getOrderIndex() == null) {
            Integer maxOrder = exerciseQuestionRepository.findMaxOrderIndexByExerciseId(exercise.getId()).orElse(0);
            question.setOrderIndex(maxOrder + 1);
        }

        if (req.getMedia() != null && req.getMediaType() != null && StringUtils.isNotBlank(req.getMediaType())) {
            var mediaUrl = fileService.uploadFile(req.getMedia(), req.getMediaType());
            question.setMetadataJson(mediaUrl.getUrl());
        }

        // 4) Save & map to response
        ExerciseQuestion saved = exerciseQuestionRepository.save(question);
        return exercisesQuestionsMapper.toExerciseQuestionResponse(saved);
    }

    /**
     * Update exercise question
     */
    @Transactional
    public ExerciseQuestionResponse updateExerciseQuestion(String id,
                                                           @Valid ExerciseQuestionUpdateRequest req) throws IOException {
        // 1) Tìm câu hỏi
        ExerciseQuestion q = exerciseQuestionRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.QUESTION_NOT_FOUND));

        // 2) Nếu đổi questionText -> kiểm tra trùng trong cùng exercise
        String newText = req.getQuestionText().trim();
        if (!newText.equalsIgnoreCase(q.getQuestionText())) {
            boolean exists = exerciseQuestionRepository
                    .existsByExerciseIdAndQuestionTextIgnoreCaseAndIdNot(
                            q.getExercise().getId(), newText, q.getId());
            if (exists) throw new AppException(ErrorCode.QUESTION_ALREADY_EXISTS);
        }

        // 3) Ánh xạ field được phép sửa
        q.setType(req.getType());
        q.setQuestionText(newText);
        if (req.getMedia() != null && req.getMediaType() != null && StringUtils.isNotBlank(req.getMediaType())) {
            var mediaUrl = fileService.uploadFile(req.getMedia(), req.getMediaType());
            q.setMetadataJson(mediaUrl.getUrl());
        }
        q.setScoreWeight(req.getScoreWeight());

        // 4) Xử lý orderIndex (nếu client gửi)
        if (req.getOrderIndex() != null && !req.getOrderIndex().equals(q.getOrderIndex())) {
            if (req.getOrderIndex() < 1) {
                throw new AppException(ErrorCode.INVALID_INPUT);
            }
            q.setOrderIndex(req.getOrderIndex());
            // Nếu bạn muốn “dịch chuyển” các item khác khi đổi vị trí, hãy thêm logic reorder ở đây.
            // Ở ví dụ này ta để DB đảm bảo unique (exercise_id, order_index).
        }

        // 5) Lưu & trả về
        try {
            ExerciseQuestion saved = exerciseQuestionRepository.save(q);
            return exercisesQuestionsMapper.toExerciseQuestionResponse(saved);
        } catch (DataIntegrityViolationException e) {
            // Vi phạm unique (exercise_id, order_index) hoặc ràng buộc khác
            throw new AppException(ErrorCode.DUPLICATE_ORDER_INDEX);
        }
    }

    /**
     * Delete exercise question
     */
    @Transactional
    public void deleteExerciseQuestion(String id) {
        if (exerciseQuestionRepository.existsById(id)) {
            exerciseQuestionRepository.deleteById(id);
        } else {
            throw new RuntimeException("Exercise question not found with id: " + id);
        }
    }

    @Transactional(readOnly = true)
    public List<ExerciseQuestionResponse> getExerciseQuestionsByExerciseId(String exerciseId) {
        List<ExerciseQuestion> exerciseQuestions = exerciseQuestionRepository
                .findByExerciseIdOrderByOrderIndexAsc(exerciseId);

        if (exerciseQuestions.isEmpty()) {
            return Collections.emptyList();
        }

        return exerciseQuestions.stream()
                .map(exercisesQuestionsMapper::toExerciseQuestionResponse)
                .toList();
    }

    @Transactional
    public Integer importExerciseQuestions(String exerciseId, MultipartFile file) {
        int count = 0;
        try (InputStream is = file.getInputStream();
             Workbook workbook = WorkbookFactory.create(is)) {

            Sheet sheet = workbook.getSheetAt(0);
            Iterator<Row> rows = sheet.iterator();

            // Bỏ qua dòng header
            if (rows.hasNext()) rows.next();

            while (rows.hasNext()) {
                Row row = rows.next();

                // Đọc từng cột theo thứ tự
                String typeStr = getCellValue(row.getCell(0));
                String questionText = getCellValue(row.getCell(1));
                String metadataJson = getCellValue(row.getCell(2));
                String scoreWeightStr = getCellValue(row.getCell(3));
                String orderIndexStr = getCellValue(row.getCell(4));

                if (typeStr == null || questionText == null) continue;

                // Parse enum
                QuestionType type = QuestionType.valueOf(typeStr.trim().toUpperCase());

                // Parse số
                Integer scoreWeight = scoreWeightStr != null && !scoreWeightStr.isBlank()
                        ? Integer.parseInt(scoreWeightStr) : null;
                Integer orderIndex = orderIndexStr != null && !orderIndexStr.isBlank()
                        ? Integer.parseInt(orderIndexStr) : null;

                // Tạo entity
                ExerciseQuestion q = ExerciseQuestion.builder()
                        .exercise(Exercise.builder().id(exerciseId).build())
                        .type(type)
                        .questionText(questionText)
                        .metadataJson(metadataJson)
                        .scoreWeight(scoreWeight)
                        .orderIndex(orderIndex)
                        .build();

                exerciseQuestionRepository.save(q);
                count++;
            }
        } catch (Exception e) {
            throw new RuntimeException("Import failed: " + e.getMessage(), e);
        }
        return count;
    }

    private String getCellValue(Cell cell) {
        if (cell == null) return null;
        return switch (cell.getCellType()) {
            case STRING -> cell.getStringCellValue();
            case NUMERIC -> String.valueOf((int) cell.getNumericCellValue());
            case BOOLEAN -> String.valueOf(cell.getBooleanCellValue());
            case FORMULA -> cell.getCellFormula();
            default -> null;
        };
    }


    public ExerciseQuestionResponse getExerciseQuestionById(String id) {
        ExerciseQuestion exerciseQuestion = exerciseQuestionRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.QUESTION_NOT_FOUND));
        return exercisesQuestionsMapper.toExerciseQuestionResponse(exerciseQuestion);
    }
}











