package com.hideyoshi.course.service;

import com.hideyoshi.course.constant.MediaType;
import com.hideyoshi.course.dto.request.CourseCreationRequest;
import com.hideyoshi.course.dto.request.CourseUpdateRequest;
import com.hideyoshi.course.dto.response.CourseResponse;
import com.hideyoshi.course.dto.response.CourseThemeResponse;
import com.hideyoshi.course.entity.Course;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.CourseMapper;
import com.hideyoshi.course.repository.CourseRepository;
import com.hideyoshi.course.repository.httpClient.IdentityClient;
import com.hideyoshi.course.utils.File.FileService;
import com.hideyoshi.course.utils.File.PageResponse;
import jakarta.annotation.Nullable;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class CourseService {

    CourseRepository courseRepository;
    CourseMapper courseMapper;
    FileService fileService;
    IdentityClient identityClient;


    /**
     * Create a new course
     */
    public CourseResponse createCourse(CourseCreationRequest courseCreationRequest, MultipartFile file) throws IOException {
        Course courseExists = courseRepository.findByTitle((courseCreationRequest.getTitle()));
        if (courseExists != null) {
            throw new AppException(ErrorCode.COURSE_ALREADY_EXISTS);
        }
        if (file != null && !file.isEmpty()) {
            var imageUrl = fileService.uploadFile(file, MediaType.IMAGE);
            courseCreationRequest.setImageUrl(imageUrl.getUrl());
        }
        var course = courseMapper.toCourse(courseCreationRequest);
        Course courses = courseRepository.save(course);
        return courseMapper.toCourseResponse(courses);
    }

    /**
     * Get course by ID
     */
    @Transactional(readOnly = true)
    public CourseResponse getCourseById(String id) {
        Course course = courseRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.COURSE_NOT_FOUND));

        return  courseMapper.toCourseResponse(course);
    }

    /**
     * Get all course
     */
    @Transactional(readOnly = true)
    public Page<CourseResponse> getAllCourses(String keyword, int page, int size, String sort, String direction) {
        keyword = keyword == null ? "" : keyword.trim();
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.fromString(direction), sort));
        Page<Course> result = courseRepository.searchCourses(keyword, pageable);
        return result.map(courseMapper::toCourseResponse);
    }

    /**
     * Get published course only
     */
    @Transactional(readOnly = true)
    public List<CourseResponse> getPublishedCourses() {
        List<Course> cours = courseRepository.findAll().stream()
                .filter(Course::isPublished)
                .toList();
        List<CourseResponse> courseResponses = new ArrayList<>();
        for (Course course : cours) {
            courseResponses.add(courseMapper.toCourseResponse(course));
        }
        return courseResponses;
    }

    /**
     * Get course by level
     */
    @Transactional(readOnly = true)
    public PageResponse<CourseResponse> getCoursesByLevel(String level, int page, int size, String sort, String direction) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.fromString(direction), sort));
        Page<Course> pageData = courseRepository.findByLevelIgnoreCase(level, pageable);

        List<CourseResponse> items = pageData.getContent()
                .stream()
                .map(courseMapper::toCourseResponse)
                .toList();

        return PageResponse.<CourseResponse>builder()
                .currentPage(pageData.getNumber())
                .totalPages(pageData.getTotalPages())
                .pageSize(pageData.getSize())
                .totalElements(pageData.getTotalElements())
                .data(items)
                .build();
    }

    /**
     * Update course
     */
    public CourseResponse updateCourse(String id, CourseUpdateRequest courseUpdateRequest, MultipartFile file) throws IOException {
        Course courseExists = courseRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.COURSE_NOT_FOUND));

        courseExists.setTitle(courseUpdateRequest.getTitle());
        courseExists.setDescription(courseUpdateRequest.getDescription());
        courseExists.setLanguage(courseUpdateRequest.getLanguage());
        courseExists.setLevel(courseUpdateRequest.getLevel());
        courseExists.setPublished(courseUpdateRequest.isPublished());
        if (file != null) {
            var imageUrl = fileService.uploadFile(file, MediaType.IMAGE);
            courseExists.setImageUrl(imageUrl.getUrl());
            courseUpdateRequest.setImageUrl(imageUrl.getUrl());
        } else {
            courseUpdateRequest.setImageUrl(courseExists.getImageUrl());
        }
        return courseMapper.toCourseResponse(courseRepository.save(courseExists));
    }

    /**
     * Delete course
     */
    public void deleteCourse(String id) {
        if (courseRepository.existsById(id)) {
            courseRepository.deleteById(id);
        } else {
            throw new RuntimeException("Course not found with id: " + id);
        }
    }

    public Page<CourseResponse> getAllCoursesPublished(String keyword, int page, int size, String sort, String direction) {
        keyword = keyword == null ? "" : keyword.trim();
        var profile = identityClient.getMyProfile();
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.fromString(direction), sort));
        Page<Course> result = courseRepository.searchCoursesPublished(keyword, profile.getResult().getProficiencyLevel(), profile.getResult().getTargetLanguage(), pageable);
        return result.map(courseMapper::toCourseResponse);
    }

    public List<CourseThemeResponse> getAllCategory() {
        var profile = identityClient.getMyProfile();
        List<CourseThemeResponse> courseThemeResponses = courseRepository.findAllThemeWithCount(profile.getResult().getProficiencyLevel());
        if (courseThemeResponses.isEmpty()) {
            return new ArrayList<>();
        }
        return courseThemeResponses;
    }

    public List<CourseThemeResponse> getAllCategoryForAdmin() {
        List<CourseThemeResponse> courseThemeResponses = courseRepository.findAllThemeWithCountForAdmin();
        if (courseThemeResponses.isEmpty()) {
            return new ArrayList<>();
        }
        return courseThemeResponses;
    }

    public CourseResponse publishCourse(String id) {
        Course courseExists = courseRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.COURSE_NOT_FOUND));
        courseExists.setPublished(!courseExists.isPublished());
        return courseMapper.toCourseResponse(courseRepository.save(courseExists));
    }

    @Transactional
    public Integer importCourses(MultipartFile excelFile, @Nullable MultipartFile[] images) {
        // Validate file Excel
        if (excelFile == null || excelFile.isEmpty()) {
            throw new AppException(ErrorCode.COURSE_IMPORT_EMPTY_FILE);
        }
        String originalName = excelFile.getOriginalFilename() == null ? "" : excelFile.getOriginalFilename();
        String contentType = excelFile.getContentType() == null ? "" : excelFile.getContentType();
        if (!(originalName.toLowerCase().endsWith(".xlsx") || contentType.contains("sheet") || contentType.contains("excel"))) {
            throw new AppException(ErrorCode.COURSE_IMPORT_INVALID_FORMAT);
        }

        final List<CourseCreationRequest> courseCreationRequests = new ArrayList<>();

        try (Workbook workbook = new XSSFWorkbook(excelFile.getInputStream())) {
            Sheet sheet = workbook.getSheetAt(0);
            DataFormatter fmt = new DataFormatter();

            int rowIndex = 0;
            for (Row row : sheet) {
                if (rowIndex++ == 0) continue; // bỏ header

                // Đọc an toàn từng cột (trim)
                String title = row == null ? "" : fmt.formatCellValue(row.getCell(0)).trim();
                String theme = row == null ? "" : fmt.formatCellValue(row.getCell(1)).trim();
                String description = row == null ? "" : fmt.formatCellValue(row.getCell(2)).trim();
                String language = row == null ? "" : fmt.formatCellValue(row.getCell(3)).trim();
                String level = row == null ? "" : fmt.formatCellValue(row.getCell(4)).trim();

                // Bỏ qua dòng trống hoàn toàn
                if ((title + theme + description + language + level).isEmpty()) {
                    continue;
                }

                // Validate tối thiểu cho mỗi dòng
                if (title.isEmpty() || language.isEmpty() || level.isEmpty()) {
                    throw new AppException(ErrorCode.COURSE_IMPORT_INVALID_ROW);
                }

                CourseCreationRequest cr = new CourseCreationRequest();
                cr.setTitle(title);
                cr.setTheme(theme);
                cr.setDescription(description);
                cr.setLanguage(language);
                cr.setLevel(level);
                courseCreationRequests.add(cr);
            }
        } catch (IOException ioe) {
            log.error("IO Exception", ioe);
            throw new AppException(ErrorCode.COURSE_IMPORT_FAILED);
        } catch (RuntimeException re) {
            log.error("Runtime Exception", re);
            throw new AppException(ErrorCode.COURSE_IMPORT_FAILED);
        }

        if (images != null && images.length > 0 && !courseCreationRequests.isEmpty()) {
            int limit = Math.min(images.length, courseCreationRequests.size());
            for (int i = 0; i < limit; i++) {
                MultipartFile img = images[i];
                if (img == null || img.isEmpty()) continue;
                try {
                    var uploaded = fileService.uploadFile(img, MediaType.IMAGE);
                    if (uploaded != null && uploaded.getUrl() != null) {
                        courseCreationRequests.get(i).setImageUrl(uploaded.getUrl());
                    }
                } catch (Exception ex) {
                    log.error("Failed to upload image", ex);
                }
            }
        }

        // Map sang entity và lưu DB
        if (courseCreationRequests.isEmpty()) {
            return 0;
        }

        List<Course> toSave = new ArrayList<>(courseCreationRequests.size());
        for (CourseCreationRequest cr : courseCreationRequests) {
            Course entity = new Course();
            entity.setTitle(cr.getTitle());
            entity.setTheme(cr.getTheme() == null ? "" : cr.getTheme());
            entity.setDescription(cr.getDescription() == null ? "" : cr.getDescription());
            entity.setLanguage(cr.getLanguage());
            entity.setLevel(cr.getLevel());
            entity.setImageUrl(cr.getImageUrl()); // có thể null
            toSave.add(entity);
        }

        courseRepository.saveAll(toSave);
        return toSave.size();
    }

    public Page<CourseResponse> getAllCoursesInProgress(String keyword, int page, int size, String sort, String direction) {
        keyword = keyword == null ? "" : keyword.trim();
        var profile = identityClient.getMyProfile();
        var userId = SecurityContextHolder.getContext().getAuthentication().getName();
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.fromString(direction), sort));
        Page<Course> result = courseRepository.searchCoursesInProgress(keyword, userId, profile.getResult().getProficiencyLevel(), profile.getResult().getTargetLanguage(), pageable);
        return result.map(courseMapper::toCourseResponse);
    }

    public Page<CourseResponse> getAllCoursesCompleted(String keyword, int page, int size, String sort, String direction) {
        keyword = keyword == null ? "" : keyword.trim();
        var profile = identityClient.getMyProfile();
        var userId = SecurityContextHolder.getContext().getAuthentication().getName();
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.fromString(direction), sort));
        Page<Course> result = courseRepository.searchCoursesCompleted(keyword, userId, profile.getResult().getProficiencyLevel(), profile.getResult().getTargetLanguage(), pageable);
        return result.map(courseMapper::toCourseResponse);
    }

    public Page<CourseResponse> getAllCoursesSuggest(String keyword, int page, int size, String sort, String direction) {
        keyword = keyword == null ? "" : keyword.trim();
        var profile = identityClient.getMyProfile();
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.fromString(direction), sort));
        Page<Course> result = courseRepository.searchCoursesSuggest(keyword, profile.getResult().getProficiencyLevel(), profile.getResult().getTargetLanguage(), pageable);
        return result.map(courseMapper::toCourseResponse);
    }
}












