package com.hideyoshi.course.dto.response.placement;

import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.Instant;

@Getter
@Setter
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementAnswerResponse {
    String id;

    String questionId;

    String answer;

    Boolean correct;

    Instant createdAt;

    Instant updatedAt;
}
