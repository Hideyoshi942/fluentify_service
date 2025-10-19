package com.hideyoshi.course.service.placement;

import com.hideyoshi.course.constant.ExerciseDifficulty;
import com.hideyoshi.course.constant.QuestionType;
import com.hideyoshi.course.constant.Skill;
import com.hideyoshi.course.dto.request.placement.PlacementQuestionCreationRequest;
import com.hideyoshi.course.dto.request.placement.PlacementQuestionUpdateRequest;
import com.hideyoshi.course.dto.response.placement.PlacementQuestionResponse;
import com.hideyoshi.course.entity.placement.PlacementQuestion;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.placement.PlacementQuestionMapper;
import com.hideyoshi.course.repository.placement.PlacementQuestionRepository;
import com.hideyoshi.course.repository.placement.PlacementRepository;
import com.hideyoshi.course.utils.File.FileService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.lang3.StringUtils;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellValue;
import org.apache.poi.ss.usermodel.FormulaEvaluator;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.usermodel.WorkbookFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Service
@RequiredArgsConstructor
@Slf4j
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class PlacementQuestionService {
    PlacementQuestionRepository placementQuestionRepository;
    PlacementQuestionMapper placementQuestionMapper;
    PlacementRepository placementRepository;
    FileService fileService;

    public List<PlacementQuestionResponse> getAllPlacementQuestions() {
        List<PlacementQuestion> allQuestions = placementQuestionRepository.findAll();
        Collections.shuffle(allQuestions); // trộn ngẫu nhiên
        return allQuestions.stream()
                .limit(30) // lấy 30 phần tử đầu tiên
                .map(placementQuestionMapper::toPlacementQuestionResponse)
                .toList();
    }

    public PlacementQuestionResponse getPlacementQuestionById(String id) {
        return placementQuestionRepository.findById(id).map(placementQuestionMapper::toPlacementQuestionResponse)
                .orElseThrow(() -> new AppException(ErrorCode.PLACEMENT_QUESTION_NOT_FOUND));
    }

    public Page<PlacementQuestionResponse> getAllPlacementQuestionsAdmin(String keyword, int page, int size, String sort, String direction) {
        keyword = keyword != null ? keyword : "";
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.fromString(direction), sort));
        return placementQuestionRepository.findAllPlacementQuestion(keyword, pageable).map(placementQuestionMapper::toPlacementQuestionResponse);
    }

    public PlacementQuestionResponse createPlacementQuestion(PlacementQuestionCreationRequest placementQuestionCreationRequest, MultipartFile file) throws IOException {
        if (!placementRepository.existsById(placementQuestionCreationRequest.getPlacementId())) {
            throw new AppException(ErrorCode.PLACEMENT_NOT_FOUND);
        }
        if (placementQuestionRepository.existsByStem(placementQuestionCreationRequest.getStem())) {
            throw new AppException(ErrorCode.PLACEMENT_QUESTION_ALREADY_EXISTS);
        }
        PlacementQuestion placementQuestion = placementQuestionMapper.toPlacementQuestion(placementQuestionCreationRequest);
        if (file != null && placementQuestionCreationRequest.getMediaType() != null && StringUtils.isNotBlank(placementQuestionCreationRequest.getMediaType())) {
            var mediaUrl = fileService.uploadFile(file, placementQuestionCreationRequest.getMediaType());
            placementQuestion.setMediaUrl(mediaUrl.getUrl());
        }
        return placementQuestionMapper.toPlacementQuestionResponse(placementQuestionRepository.save(placementQuestion));
    }

    public PlacementQuestionResponse updatePlacementQuestion(String id, PlacementQuestionUpdateRequest placementQuestionUpdateRequest, MultipartFile file) throws IOException {
        PlacementQuestion placementQuestion = placementQuestionRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.PLACEMENT_QUESTION_NOT_FOUND));
        placementQuestionMapper.updatePlacementQuestionFromPlacementQuestionCreationRequest(placementQuestion, placementQuestionUpdateRequest);
        if (file != null && placementQuestionUpdateRequest.getMediaType() != null && StringUtils.isNotBlank(placementQuestionUpdateRequest.getMediaType())) {
            var mediaUrl = fileService.uploadFile(file, placementQuestionUpdateRequest.getMediaType());
            placementQuestion.setMediaUrl(mediaUrl.getUrl());
        }
        return placementQuestionMapper.toPlacementQuestionResponse(placementQuestionRepository.save(placementQuestion));
    }

    public Boolean deletePlacementQuestion(String id) {
        if (placementQuestionRepository.existsById(id)) {
            placementQuestionRepository.deleteById(id);
            return true;
        }
        return false;
    }

    @Transactional
    public Integer importPlacementQuestions(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new AppException(ErrorCode.FILE_EMPTY);
        }

        final int BATCH_SIZE = 200;
        int imported = 0;
        List<PlacementQuestion> buffer = new ArrayList<>(BATCH_SIZE);

        try (InputStream is = file.getInputStream(); Workbook wb = WorkbookFactory.create(is)) {
            Sheet sheet = wb.getNumberOfSheets() > 0 ? wb.getSheetAt(0) : null;
            if (sheet == null) throw new AppException(ErrorCode.FILE_IMPORT_FAILED);

            // Map header -> column index (không phụ thuộc thứ tự)
            Row header = sheet.getRow(sheet.getFirstRowNum());
            Map<String, Integer> col = mapHeader(header);

            // Kiểm tra bắt buộc các cột
            requireColumns(col, "skill", "leveltag", "type", "difficulty", "stem", "explanation");

            int first = sheet.getFirstRowNum() + 1; // sau header
            int last = sheet.getLastRowNum();

            for (int i = first; i <= last; i++) {
                Row row = sheet.getRow(i);
                if (row == null) continue;

                String stem = readString(row.getCell(col.get("stem")));
                if (stem == null || stem.isBlank()) {
                    // Hàng không có stem thì bỏ qua
                    continue;
                }

                String skillRaw = readString(row.getCell(col.get("skill")));
                String typeRaw  = readString(row.getCell(col.get("type")));
                String diffRaw  = readString(row.getCell(col.get("difficulty")));
                String explanation = readString(row.getCell(col.get("explanation")));

                try {
                    Skill skill = parseEnum(skillRaw, Skill.class);
                    QuestionType type = parseEnum(typeRaw, QuestionType.class);
                    ExerciseDifficulty difficulty = parseEnum(diffRaw, ExerciseDifficulty.class);

                    PlacementQuestion pq = new PlacementQuestion();
                    pq.setSkill(skill);
                    pq.setType(type);
                    pq.setDifficulty(difficulty);
                    pq.setStem(stem.trim());
                    pq.setExplanation(explanation != null ? explanation.trim() : null);

                    buffer.add(pq);

                    if (buffer.size() >= BATCH_SIZE) {
                        placementQuestionRepository.saveAll(buffer);
                        imported += buffer.size();
                        buffer.clear();
                    }
                } catch (IllegalArgumentException ex) {
                    // Nếu parse enum lỗi, ghi log và bỏ qua hàng này
                    log.warn("Row {}: invalid enum value(s) [skill={}, levelTag={}, type={}, difficulty={}]",
                            i + 1, skillRaw, typeRaw, diffRaw);
                }
            }

            if (!buffer.isEmpty()) {
                placementQuestionRepository.saveAll(buffer);
                imported += buffer.size();
                buffer.clear();
            }

            return imported;
        } catch (IOException e) {
            log.error("Import placement questions failed", e);
            throw new AppException(ErrorCode.FILE_IMPORT_FAILED);
        }
    }

    /* ==================== Helpers ==================== */

    private Map<String, Integer> mapHeader(Row header) {
        if (header == null) throw new AppException(ErrorCode.FILE_IMPORT_FAILED);
        Map<String, Integer> map = new HashMap<>();
        short last = header.getLastCellNum();
        for (int c = 0; c < last; c++) {
            Cell cell = header.getCell(c);
            String name = readString(cell);
            if (name != null) {
                // Chuẩn hóa: bỏ space/underscore, lower-case
                String key = normalizeHeader(name);
                map.put(key, c);
            }
        }
        return map;
    }

    private String normalizeHeader(String s) {
        return s.trim().toLowerCase(Locale.ROOT).replaceAll("[ _-]+", "");
    }

    private void requireColumns(Map<String, Integer> col, String... required) {
        List<String> missing = new ArrayList<>();
        for (String r : required) {
            if (!col.containsKey(r)) missing.add(r);
        }
        if (!missing.isEmpty()) {
            throw new AppException(ErrorCode.FILE_IMPORT_FAILED);
        }
    }

    private String readString(Cell cell) {
        if (cell == null) return null;
        return switch (cell.getCellType()) {
            case STRING -> cell.getStringCellValue();
            case BOOLEAN -> String.valueOf(cell.getBooleanCellValue());
            case NUMERIC -> {
                double d = cell.getNumericCellValue();
                if (Math.floor(d) == d) {
                    yield String.valueOf((long) d);
                } else {
                    yield String.valueOf(d);
                }
            }
            case FORMULA -> {
                FormulaEvaluator fe = cell.getSheet().getWorkbook().getCreationHelper().createFormulaEvaluator();
                CellValue cv = fe.evaluate(cell);
                if (cv == null) yield null;
                yield switch (cv.getCellType()) {
                    case STRING -> cv.getStringValue();
                    case BOOLEAN -> String.valueOf(cv.getBooleanValue());
                    case NUMERIC -> {
                        double d2 = cv.getNumberValue();
                        if (Math.floor(d2) == d2) yield String.valueOf((long) d2);
                        else yield String.valueOf(d2);
                    }
                    default -> null;
                };
            }
            default -> null;
        };
    }

    private <E extends Enum<E>> E parseEnum(String raw, Class<E> enumClass) {
        if (raw == null) throw new IllegalArgumentException("null " + enumClass.getSimpleName());
        // Chuẩn hóa: upper-case, thay space/dấu gạch bằng underscore
        String key = raw.trim()
                .toUpperCase(Locale.ROOT)
                .replaceAll("[ -]+", "_");
        return Enum.valueOf(enumClass, key);
    }

    public Boolean deleteAllPlacementQuestion() {
        if (placementQuestionRepository.count() > 0) {
            placementQuestionRepository.deleteAll();
            return true;
        }
        return false;
    }
}
