package com.hideyoshi.course.service.placement;

import com.hideyoshi.course.dto.request.placement.PlacementAnswerCreationRequest;
import com.hideyoshi.course.dto.request.placement.PlacementAnswerUpdateRequest;
import com.hideyoshi.course.dto.response.placement.PlacementAnswerResponse;
import com.hideyoshi.course.entity.placement.PlacementAnswer;
import com.hideyoshi.course.entity.placement.PlacementQuestion;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.placement.PlacementAnswerMapper;
import com.hideyoshi.course.repository.placement.PlacementAnswerRepository;
import com.hideyoshi.course.repository.placement.PlacementQuestionRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellValue;
import org.apache.poi.ss.usermodel.FormulaEvaluator;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.usermodel.WorkbookFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.CollectionUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class PlacementAnswerService {
    PlacementAnswerRepository placementAnswerRepository;
    PlacementAnswerMapper placementAnswerMapper;
    PlacementQuestionRepository placementQuestionRepository;

    public List<PlacementAnswerResponse> getPlacementAnswerByPlacementQuestionId(String id) {
        List<PlacementAnswer> placementAnswers = placementAnswerRepository.findByQuestion_Id(id);
        if (CollectionUtils.isEmpty(placementAnswers)) {
            return Collections.emptyList();
        }
        return placementAnswers.stream().map(placementAnswerMapper::toPlacementAnswerResponse).toList();
    }

    public PlacementAnswerResponse createPlacementAnswer(PlacementAnswerCreationRequest placementAnswerCreationRequest) {
        PlacementAnswer placementAnswer = placementAnswerMapper.toPlacementAnswer(placementAnswerCreationRequest);
        return placementAnswerMapper.toPlacementAnswerResponse(placementAnswerRepository.save(placementAnswer));
    }

    public PlacementAnswerResponse updatePlacementAnswer(String id, PlacementAnswerUpdateRequest placementAnswerUpdateRequest) {
        PlacementAnswer existingAnswer = placementAnswerRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.PLACEMENT_ANSWER_NOT_FOUND));
        placementAnswerMapper.updatePlacementAnswerFromPlacementAnswerCreationRequest(existingAnswer, placementAnswerUpdateRequest);
        return placementAnswerMapper.toPlacementAnswerResponse(placementAnswerRepository.save(existingAnswer));
    }

    public Boolean deletePlacementAnswer(String id) {
        if (placementAnswerRepository.existsById(id)) {
            placementAnswerRepository.deleteById(id);
            return true;
        }
        return false;
    }

    @Transactional
    public Integer importAnswers(MultipartFile file, String placementQuestionId) {
        if (file == null || file.isEmpty()) {
            throw new AppException(ErrorCode.FILE_EMPTY);
        }

        PlacementQuestion question = placementQuestionRepository.findById(placementQuestionId)
                .orElseThrow(() -> new AppException(ErrorCode.PLACEMENT_QUESTION_NOT_FOUND));

        // Nếu muốn "replace all", bỏ comment 2 dòng sau:
        // List<PlacementAnswer> old = placementAnswerRepository.findByQuestion_Id(placementQuestionId);
        // placementAnswerRepository.deleteAllInBatch(old);

        int imported = 0;
        final int BATCH_SIZE = 200;
        List<PlacementAnswer> buffer = new ArrayList<>(BATCH_SIZE);

        try (InputStream is = file.getInputStream(); Workbook wb = WorkbookFactory.create(is)) {
            Sheet sheet = wb.getNumberOfSheets() > 0 ? wb.getSheetAt(0) : null;
            if (sheet == null) {
                throw new AppException(ErrorCode.FILE_IMPORT_FAILED);
            }

            int first = sheet.getFirstRowNum();
            int last = sheet.getLastRowNum();

            // Bỏ header nếu hàng đầu có "answer"/"correct"
            if (containsHeader(sheet.getRow(first))) {
                first += 1;
            }

            for (int i = first; i <= last; i++) {
                Row row = sheet.getRow(i);
                if (row == null) continue;

                String answer = readString(row.getCell(0));
                if (answer == null || answer.isBlank()) {
                    // Bỏ qua hàng trống hoặc thiếu answer
                    continue;
                }

                Boolean correct = readBoolean(row.getCell(1));
                // Nếu ô correct trống => coi như false
                boolean isCorrect = Boolean.TRUE.equals(correct);

                PlacementAnswer entity = new PlacementAnswer();
                entity.setAnswer(answer.trim());
                entity.setCorrect(isCorrect);
                entity.setQuestion(question);

                buffer.add(entity);

                if (buffer.size() >= BATCH_SIZE) {
                    placementAnswerRepository.saveAll(buffer);
                    imported += buffer.size();
                    buffer.clear();
                }
            }

            if (!buffer.isEmpty()) {
                placementAnswerRepository.saveAll(buffer);
                imported += buffer.size();
                buffer.clear();
            }

            return imported;
        } catch (IOException e) {
            log.error("Import placement answers failed", e);
            throw new AppException(ErrorCode.FILE_IMPORT_FAILED);
        }
    }

    /* ==================== Helpers ==================== */

    private boolean containsHeader(Row row) {
        if (row == null) return false;
        String c0 = readString(row.getCell(0));
        String c1 = readString(row.getCell(1));
        return (c0 != null && "answer".equalsIgnoreCase(c0.trim()))
                || (c1 != null && "correct".equalsIgnoreCase(c1.trim()));
    }

    private String readString(Cell cell) {
        if (cell == null) return null;
        return switch (cell.getCellType()) {
            case STRING -> cell.getStringCellValue();
            case BOOLEAN -> String.valueOf(cell.getBooleanCellValue());
            case NUMERIC -> {
                // Tránh format số 1.0 -> "1"
                double d = cell.getNumericCellValue();
                if (Math.floor(d) == d) {
                    yield String.valueOf((long) d);
                } else {
                    yield String.valueOf(d);
                }
            }
            case FORMULA -> {
                // Evaluate cơ bản: lấy cached string/boolean/numeric
                FormulaEvaluator fe = cell.getSheet().getWorkbook().getCreationHelper().createFormulaEvaluator();
                CellValue cv = fe.evaluate(cell);
                if (cv == null) yield null;
                yield switch (cv.getCellType()) {
                    case STRING -> cv.getStringValue();
                    case BOOLEAN -> String.valueOf(cv.getBooleanValue());
                    case NUMERIC -> {
                        double d2 = cv.getNumberValue();
                        if (Math.floor(d2) == d2) {
                            yield String.valueOf((long) d2);
                        } else {
                            yield String.valueOf(d2);
                        }
                    }
                    default -> null;
                };
            }
            default -> null;
        };
    }

    private Boolean readBoolean(Cell cell) {
        if (cell == null) return null;
        return switch (cell.getCellType()) {
            case BOOLEAN -> cell.getBooleanCellValue();
            case STRING -> parseBoolean(cell.getStringCellValue());
            case NUMERIC -> {
                double d = cell.getNumericCellValue();
                yield d != 0.0; // 0 -> false, khác 0 -> true
            }
            case FORMULA -> {
                FormulaEvaluator fe = cell.getSheet().getWorkbook().getCreationHelper().createFormulaEvaluator();
                CellValue cv = fe.evaluate(cell);
                if (cv == null) yield null;
                yield switch (cv.getCellType()) {
                    case BOOLEAN -> cv.getBooleanValue();
                    case STRING -> parseBoolean(cv.getStringValue());
                    case NUMERIC -> cv.getNumberValue() != 0.0;
                    default -> null;
                };
            }
            default -> null;
        };
    }

    private Boolean parseBoolean(String raw) {
        if (raw == null) return null;
        String s = raw.trim().toLowerCase();
        // Hỗ trợ nhiều biểu diễn
        return switch (s) {
            case "true", "t", "yes", "y", "1" -> true;
            case "false", "f", "no", "n", "0", "" -> false;
            default -> null; // không rõ -> để null (sẽ xử lý thành false ở trên)
        };
    }

    public Boolean deleteAllPlacementAnswer(String id) {
        List<PlacementAnswer> answers = placementAnswerRepository.findAllByQuestion_Id(id);
        if (!CollectionUtils.isEmpty(answers)) {
            placementAnswerRepository.deleteAllInBatch(answers);
            return Boolean.TRUE;
        }
        return Boolean.FALSE;
    }
}
