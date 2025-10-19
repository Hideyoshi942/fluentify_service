package com.hideyoshi.course.dto.request.placement;

import com.hideyoshi.course.constant.ExerciseDifficulty;
import com.hideyoshi.course.constant.MediaType;
import com.hideyoshi.course.constant.QuestionType;
import com.hideyoshi.course.constant.Skill;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;
import org.springframework.web.multipart.MultipartFile;

import java.time.Instant;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementQuestionCreationRequest {
    String placementId;

    Skill skill;

    QuestionType type; // SINGLE_CHOICE | MULTI_CHOICE

    ExerciseDifficulty difficulty;

    String stem;

    String explanation;

    String mediaType;

    Instant createdAt = Instant.now();
}
