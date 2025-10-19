package com.hideyoshi.course.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class ExerciseAnswerCreationRequest {
    Integer orderIndex;

    @NotBlank(message = "Question ID is required")
    String questionId;

    @NotBlank(message = "Content is required")
    String content;

    @NotNull(message = "Correct is required")
    boolean correct;
}
