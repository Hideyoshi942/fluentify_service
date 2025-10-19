package com.hideyoshi.course.dto.response;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
@Builder
public class ExerciseAnswerResponse {

    String id;

    Integer orderIndex;

    String content;

    boolean correct;

    String questionId;
}
