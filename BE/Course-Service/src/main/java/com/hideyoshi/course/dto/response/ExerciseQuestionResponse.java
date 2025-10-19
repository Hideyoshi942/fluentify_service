package com.hideyoshi.course.dto.response;

import com.hideyoshi.course.constant.QuestionType;
import com.hideyoshi.course.entity.Exercise;
import com.hideyoshi.course.entity.ExerciseAnswer;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.util.List;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
@Builder
public class ExerciseQuestionResponse {
    String id;

    Integer orderIndex;

    QuestionType type;

    String exerciseId;

    String questionText;

    String metadataJson;

    Integer scoreWeight;

    List<ExerciseAnswerResponse> answers;
}
