package com.hideyoshi.course.dto.request;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class ExerciseAnswerRequest {
    private String answerText;
    private boolean isCorrect;
}
