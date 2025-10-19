package com.hideyoshi.course.dto.request.placement;

import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementAnswerCreationRequest {
    String questionId;

    String answer;

    Boolean correct;
}
