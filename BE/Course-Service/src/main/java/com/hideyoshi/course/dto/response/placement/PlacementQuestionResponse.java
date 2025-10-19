package com.hideyoshi.course.dto.response.placement;

import com.hideyoshi.course.constant.ExerciseDifficulty;
import com.hideyoshi.course.constant.LevelTag;
import com.hideyoshi.course.constant.QuestionType;
import com.hideyoshi.course.constant.Skill;
import com.hideyoshi.course.entity.placement.PlacementAnswer;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.Instant;
import java.util.List;

@Getter
@Setter
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementQuestionResponse {
    String id;

    String placementId;

    Skill skill;

    QuestionType type; // SINGLE_CHOICE | MULTI_CHOICE

    ExerciseDifficulty difficulty;

    String stem;

    String explanation;

    String mediaUrl;

    Instant createdAt;

    Instant updatedAt;

    List<PlacementAnswerResponse> answers;
}
