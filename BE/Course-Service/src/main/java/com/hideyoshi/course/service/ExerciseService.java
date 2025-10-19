package com.hideyoshi.course.service;

import com.fasterxml.jackson.databind.exc.InvalidFormatException;
import com.hideyoshi.course.constant.ExerciseDifficulty;
import com.hideyoshi.course.dto.request.ExerciseCreationRequest;
import com.hideyoshi.course.dto.request.ExerciseUpdateRequest;
import com.hideyoshi.course.dto.response.ExerciseResponse;
import com.hideyoshi.course.entity.Exercise;
import com.hideyoshi.course.entity.Lesson;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.ExerciseMapper;
import com.hideyoshi.course.repository.ExerciseRepository;
import com.hideyoshi.course.repository.LessonRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.usermodel.WorkbookFactory;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.CollectionUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.function.Function;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)

public class ExerciseService {

    ExerciseRepository exerciseRepository;
    ExerciseMapper exercisesMapper;
    LessonRepository lessonRepository;

    /**
     * Create a new exercise
     */
    @Transactional
    public ExerciseResponse createExercise(ExerciseCreationRequest req) {
        // (1) load lesson bắt buộc
        Lesson lesson = lessonRepository.findById(req.getLessonId())
                .orElseThrow(() -> new AppException(ErrorCode.LESSON_NOT_FOUND));

        // (2) chuẩn hóa title (trim, collapse spaces, lowercase nếu muốn unique case-insensitive)
        String normalizedTitle = req.getTitle().trim();
        req.setTitle(normalizedTitle);

        // (3) map entity
        Exercise exercise = exercisesMapper.toExercise(req);
        exercise.setLesson(lesson);

        // (4) gán orderIndex mặc định (nếu null)
        if (exercise.getOrderIndex() == null) {
            Integer maxOrder = exerciseRepository.findMaxOrderIndexByLessonId(lesson.getId()).orElse(0);
            exercise.setOrderIndex(maxOrder + 1);
        }

        try {
            Exercise saved = exerciseRepository.save(exercise);
            return exercisesMapper.toExerciseResponse(saved);
        } catch (DataIntegrityViolationException e) {
            throw new AppException(ErrorCode.EXERCISE_ALREADY_EXISTS);
        }
    }

    /**
     * Get exercise by lesson ID
     */
    @Transactional(readOnly = true)
    public List<ExerciseResponse> getExercisesByLessonId(String lessonId) {
        List<Exercise> exercises = exerciseRepository.findByLesson_Id(lessonId);
        if (CollectionUtils.isEmpty(exercises)) {
            return new ArrayList<>();
        }

        return exercises.stream().map(exercisesMapper::toExerciseResponse).sorted(Comparator.comparing(ExerciseResponse::getOrderIndex)).toList();
    }

    /**
     * Update exercise
     */
    @Transactional
    public ExerciseResponse updateExercise(String id, ExerciseUpdateRequest exerciseUpdateRequest) {
        Exercise exercise = exerciseRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.EXERCISE_NOT_FOUND));

        exercisesMapper.exerciseUpdateRequestToExercise(exerciseUpdateRequest, exercise);

        return exercisesMapper.toExerciseResponse(exerciseRepository.save(exercise));
    }

    /**
     * Delete exercise
     */
    @Transactional
    public void deleteExercise(String id) {
        if (exerciseRepository.existsById(id)) {
            exerciseRepository.deleteById(id);
        } else {
            throw new RuntimeException("Exercise not found with id: " + id);
        }
    }

    @Transactional
    public Integer importExercise(String lessonId, MultipartFile file) {
        List<Exercise> exercises = new ArrayList<>();
        try (InputStream is = file.getInputStream();
             Workbook workbook = new XSSFWorkbook(is)) {

            Sheet sheet = workbook.getSheetAt(0); // Lấy sheet đầu tiên
            Iterator<Row> rows = sheet.iterator();

            int rowNumber = 0;
            while (rows.hasNext()) {
                Row currentRow = rows.next();

                // Bỏ qua header row
                if (rowNumber++ == 0) {
                    continue;
                }

                Exercise exercise = new Exercise();
                exercise.setLesson(Lesson.builder().id(lessonId).build());
                exercise.setTitle(getCellValue(currentRow.getCell(0)));
                exercise.setDescription(getCellValue(currentRow.getCell(1)));
                exercise.setDifficulty(ExerciseDifficulty.valueOf(
                        getCellValue(currentRow.getCell(2)).toUpperCase()
                ));
                exercise.setMaxScore(Integer.parseInt(getCellValue(currentRow.getCell(3))));

                String timeLimitVal = getCellValue(currentRow.getCell(4));
                exercise.setTimeLimitSec(
                        timeLimitVal == null || timeLimitVal.isBlank() ? null : Integer.parseInt(timeLimitVal)
                );

                String orderIndexVal = getCellValue(currentRow.getCell(5));
                exercise.setOrderIndex(
                        orderIndexVal == null || orderIndexVal.isBlank() ? null : Integer.parseInt(orderIndexVal)
                );

                exercises.add(exercise);
            }

            // Lưu tất cả exercises vào DB
            exerciseRepository.saveAll(exercises);

        } catch (IOException e) {
            throw new RuntimeException("Failed to import Excel file: " + e.getMessage(), e);
        }
        return exercises.size();
    }

    private String getCellValue(Cell cell) {
        if (cell == null) return null;
        if (cell.getCellType() == CellType.STRING) {
            return cell.getStringCellValue().trim();
        } else if (cell.getCellType() == CellType.NUMERIC) {
            return String.valueOf((int) cell.getNumericCellValue());
        } else if (cell.getCellType() == CellType.BOOLEAN) {
            return String.valueOf(cell.getBooleanCellValue());
        }
        return null;
    }
}





