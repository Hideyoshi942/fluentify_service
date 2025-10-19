package com.hideyoshi.course.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class ExerciseAnswerUpdateRequest {

    Integer orderIndex;

    @NotBlank(message = "Content is required")
    String content;

    @NotNull(message = "Correct is required")
    boolean correct;
}
