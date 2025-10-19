package com.hideyoshi.course.service;

import com.hideyoshi.course.dto.request.ExerciseAnswerCreationRequest;
import com.hideyoshi.course.dto.request.ExerciseAnswerUpdateRequest;
import com.hideyoshi.course.dto.response.ExerciseAnswerResponse;
import com.hideyoshi.course.entity.ExerciseAnswer;
import com.hideyoshi.course.entity.ExerciseQuestion;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.ExerciseAnswerMapper;
import com.hideyoshi.course.repository.ExerciseAnswerRepository;
import com.hideyoshi.course.repository.ExerciseQuestionRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.Iterator;
import java.util.List;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class ExerciseAnswerService {
    ExerciseAnswerRepository exerciseAnswerRepository;
    ExerciseAnswerMapper exerciseAnswerMapper;
    ExerciseQuestionRepository exerciseQuestionRepository;

    @Transactional
    public List<ExerciseAnswerResponse> getExerciseAnswersByExerciseQuestionId(String exerciseQuestionId) {
        // 1) Check câu hỏi tồn tại
        exerciseQuestionRepository.findById(exerciseQuestionId)
                .orElseThrow(() -> new AppException(ErrorCode.EXERCISE_QUESTION_NOT_FOUND));

        // 2) Lấy danh sách answer theo questionId
        List<ExerciseAnswer> answers = exerciseAnswerRepository.findByQuestion_Id(exerciseQuestionId);

        // 3) (Tuỳ chọn) sắp xếp theo orderIndex nếu có
        answers.sort(Comparator.comparing(
                ExerciseAnswer::getOrderIndex,
                Comparator.nullsLast(Integer::compareTo)
        ));

        // 4) Map sang response và trả về
        return answers.stream()
                .map(exerciseAnswerMapper::toExerciseAnswerResponse)
                .collect(Collectors.toList());
    }

    @Transactional
    public ExerciseAnswerResponse createExerciseAnswer(ExerciseAnswerCreationRequest request) {
        // 1) Kiểm tra câu hỏi có tồn tại không
        exerciseQuestionRepository.findById(request.getQuestionId())
                .orElseThrow(() -> new AppException(ErrorCode.EXERCISE_QUESTION_NOT_FOUND));

        // 2) Map từ request sang entity
        ExerciseAnswer exerciseAnswer = exerciseAnswerMapper.toExerciseAnswer(request);

        // 4) Lưu vào DB
        ExerciseAnswer saved = exerciseAnswerRepository.save(exerciseAnswer);

        // 5) Trả về response
        return exerciseAnswerMapper.toExerciseAnswerResponse(saved);
    }

    @Transactional
    public ExerciseAnswerResponse updateExerciseAnswer(String exerciseAnswerId, ExerciseAnswerUpdateRequest exerciseAnswerUpdateRequest) {
        ExerciseAnswer exerciseAnswer = exerciseAnswerRepository.findById(exerciseAnswerId)
                .orElseThrow(() -> new AppException(ErrorCode.EXERCISE_ANSWER_NOT_FOUND));

        // 2) Map từ request sang entity
        exerciseAnswerMapper.updateExerciseAnswerFromRequest(exerciseAnswerUpdateRequest, exerciseAnswer);

        // 4) Lưu vào DB
        ExerciseAnswer saved = exerciseAnswerRepository.save(exerciseAnswer);

        // 5) Trả về response
        return exerciseAnswerMapper.toExerciseAnswerResponse(saved);
    }

    public ExerciseAnswerResponse deleteExerciseAnswer(String exerciseAnswerId) {
        ExerciseAnswer exerciseAnswer = exerciseAnswerRepository.findById(exerciseAnswerId)
                .orElseThrow(() -> new AppException(ErrorCode.EXERCISE_ANSWER_NOT_FOUND));

        exerciseAnswerRepository.delete(exerciseAnswer);

        return exerciseAnswerMapper.toExerciseAnswerResponse(exerciseAnswer);
    }

    @Transactional
    public Integer importExerciseAnswers(String exerciseQuestionId, MultipartFile file) {
        // 1) Kiểm tra câu hỏi có tồn tại
        ExerciseQuestion exerciseQuestion = exerciseQuestionRepository.findById(exerciseQuestionId)
                .orElseThrow(() -> new AppException(ErrorCode.EXERCISE_QUESTION_NOT_FOUND));

        List<ExerciseAnswer> answers = new ArrayList<>();
        try (InputStream is = file.getInputStream(); Workbook workbook = new XSSFWorkbook(is)) {
            Sheet sheet = workbook.getSheetAt(0);
            Iterator<Row> rows = sheet.iterator();
            int rowNumber = 0;

            while (rows.hasNext()) {
                Row currentRow = rows.next();

                // Bỏ qua header
                if (rowNumber++ == 0) {
                    continue;
                }

                ExerciseAnswer answer = new ExerciseAnswer();

                // orderIndex (cột 0)
                String orderIndexVal = getCellValue(currentRow.getCell(0));
                answer.setOrderIndex(
                        orderIndexVal == null || orderIndexVal.isBlank()
                                ? null
                                : Integer.parseInt(orderIndexVal)
                );

                // content (cột 1)
                String content = getCellValue(currentRow.getCell(1));
                if (content == null || content.isBlank()) {
                    throw new AppException(ErrorCode.VALIDATION_ERROR);
                }
                answer.setContent(content);

                // correct (cột 2)
                String correctVal = getCellValue(currentRow.getCell(2));
                if (correctVal == null || correctVal.isBlank()) {
                    throw new AppException(ErrorCode.VALIDATION_ERROR);
                }
                answer.setCorrect(Boolean.parseBoolean(correctVal.trim()));

                // gán quan hệ với question
                answer.setQuestion(exerciseQuestion);

                answers.add(answer);
            }

            exerciseAnswerRepository.saveAll(answers);

        } catch (IOException e) {
            throw new RuntimeException("Failed to import Excel file: " + e.getMessage(), e);
        }

        return answers.size();
    }

    /**
     * Helper method để lấy giá trị cell dưới dạng String
     */
    private String getCellValue(Cell cell) {
        if (cell == null) return null;
        switch (cell.getCellType()) {
            case STRING:
                return cell.getStringCellValue().trim();
            case NUMERIC:
                // Nếu là số nguyên
                return String.valueOf((int) cell.getNumericCellValue());
            case BOOLEAN:
                return String.valueOf(cell.getBooleanCellValue());
            default:
                return null;
        }
    }

}
