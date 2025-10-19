package com.hideyoshi.course.dto.request;

import com.hideyoshi.course.constant.MediaType;
import com.hideyoshi.course.constant.QuestionType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class ExerciseQuestionUpdateRequest {

    @NotNull
    QuestionType type;

    /** Nội dung câu hỏi (HTML/Markdown/JSON) */
    @NotBlank(message = "Question text is required")
    String questionText;

    /** Dữ liệu bổ sung (ví dụ link audio, hình ảnh, config…) */
    MultipartFile media;

    String mediaType;

    /** Trọng số điểm của câu (null -> quy đổi) */
    Integer scoreWeight;

    Integer orderIndex;

    LocalDateTime updatedAt = LocalDateTime.now();
}
