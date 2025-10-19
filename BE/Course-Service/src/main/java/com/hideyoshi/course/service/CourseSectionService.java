package com.hideyoshi.course.service;

import com.hideyoshi.course.dto.request.CourseSectionCreationRequest;
import com.hideyoshi.course.dto.request.CourseSectionUpdateRequest;
import com.hideyoshi.course.dto.response.CourseSectionResponse;
import com.hideyoshi.course.entity.CourseSection;
import com.hideyoshi.course.entity.Course;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.CourseSectionMapper;
import com.hideyoshi.course.repository.CourseSectionRepository;
import com.hideyoshi.course.repository.CourseRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.CollectionUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class CourseSectionService {

    CourseSectionRepository courseSectionRepository;
    CourseSectionMapper courseSectionMapper;
    CourseRepository courseRepository;

    /**
     * Create a new course section
     */
    public CourseSectionResponse createCourseSection(CourseSectionCreationRequest courseSectionCreationRequest) {
        Course course = courseRepository.findById(courseSectionCreationRequest.getCourseId()).orElseThrow(() -> new AppException(ErrorCode.COURSE_NOT_FOUND));
        CourseSection courseSectionExist = courseSectionRepository.findByTitle(courseSectionCreationRequest.getTitle());
        if (courseSectionExist != null) {
            throw new AppException(ErrorCode.COURSE_SECTION_ALREADY_EXISTS);
        }
        CourseSection courseSection = courseSectionMapper.toCourseSection(courseSectionCreationRequest);
        courseSection.setCourse(course);
        return courseSectionMapper.toCourseSectionResponse(courseSectionRepository.save(courseSection));
    }

    /**
     * Update course section
     */
    public CourseSectionResponse updateCourseSection(String id, CourseSectionUpdateRequest courseSectionUpdateRequest) {
        CourseSection existing = courseSectionRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.COURSE_SECTION_NOT_FOUND));

        CourseSection duplicate = courseSectionRepository.findByTitle(courseSectionUpdateRequest.getTitle());
        if (duplicate != null && !duplicate.getId().equals(id)) {
            throw new AppException(ErrorCode.COURSE_SECTION_ALREADY_EXISTS);
        }

        // 3. Update field (có thể dùng mapper update hoặc set thủ công)
        existing.setTitle(courseSectionUpdateRequest.getTitle());
        existing.setOrderIndex(courseSectionUpdateRequest.getOrderIndex());

        // 4. Lưu & trả response
        return courseSectionMapper.toCourseSectionResponse(courseSectionRepository.save(existing));
    }


    /**
     * Delete course section
     */
    public void deleteCourseSection(String id) {
        if (courseSectionRepository.existsById(id)) {
            courseSectionRepository.deleteById(id);
        } else {
            throw new RuntimeException("Course section not found with id: " + id);
        }
    }

    public List<CourseSectionResponse> getCourseSectionsByCourseId(String courseId) {
        List<CourseSection> courseSection = courseSectionRepository.findByCourse_Id((courseId));
        if (CollectionUtils.isEmpty(courseSection)) {
            return new ArrayList<>();
        }

        return courseSection.stream().map(courseSectionMapper::toCourseSectionResponse).sorted(Comparator.comparing(CourseSectionResponse::getOrderIndex)).toList();
    }

    @Transactional
    public int importCourseSections(MultipartFile excelFile, String courseId) {
        // 1) Validate file
        if (excelFile == null || excelFile.isEmpty()) {
            throw new AppException(ErrorCode.COURSE_IMPORT_EMPTY_FILE);
        }
        String name = Optional.ofNullable(excelFile.getOriginalFilename()).orElse("");
        String type = Optional.ofNullable(excelFile.getContentType()).orElse("");
        if (!(name.toLowerCase().endsWith(".xlsx") || type.contains("sheet") || type.contains("excel"))) {
            throw new AppException(ErrorCode.COURSE_IMPORT_INVALID_FORMAT);
        }

        // 2) Kiểm tra course tồn tại
        Course course = courseRepository.findById(courseId)
                .orElseThrow(() -> new AppException(ErrorCode.COURSE_NOT_FOUND));

        List<CourseSection> toSave = new ArrayList<>();
        Set<String> usedTitle = new HashSet<>();

        try (Workbook wb = new XSSFWorkbook(excelFile.getInputStream())) {
            Sheet sheet = wb.getNumberOfSheets() > 0 ? wb.getSheetAt(0) : null;
            if (sheet == null) throw new AppException(ErrorCode.COURSE_IMPORT_INVALID_FORMAT);

            DataFormatter fmt = new DataFormatter();
            boolean headerSkipped = false;

            for (Row row : sheet) {
                if (!headerSkipped) { headerSkipped = true; continue; } // bỏ header
                if (row == null) continue;

                String title = Optional.ofNullable(row.getCell(0)).map(c -> fmt.formatCellValue(c).trim()).orElse("");
                String orderStr = Optional.ofNullable(row.getCell(1)).map(c -> fmt.formatCellValue(c).trim()).orElse("");

                if ((title + orderStr).isEmpty()) continue; // bỏ dòng trống
                if (title.isEmpty() || orderStr.isEmpty()) {
                    throw new AppException(ErrorCode.COURSE_IMPORT_INVALID_ROW);
                }

                if (!usedTitle.add(title.toLowerCase())) {
                    throw new AppException(ErrorCode.COURSE_IMPORT_DUPLICATE_TITLE);
                }

                CourseSection section = new CourseSection();
                section.setTitle(title);
                section.setOrderIndex(orderStr);
                section.setCourse(course);
                toSave.add(section);
            }
        } catch (IOException e) {
            log.error("Import sections IO error", e);
            throw new AppException(ErrorCode.COURSE_IMPORT_FAILED);
        } catch (AppException ae) {
            throw ae; // giữ nguyên lỗi business
        } catch (Exception ex) {
            log.error("Import sections runtime error", ex);
            throw new AppException(ErrorCode.COURSE_IMPORT_FAILED);
        }

        if (toSave.isEmpty()) return 0;

        courseSectionRepository.saveAll(toSave);
        return toSave.size();
    }
}












