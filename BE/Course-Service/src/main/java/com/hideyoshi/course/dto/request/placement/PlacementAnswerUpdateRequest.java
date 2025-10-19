package com.hideyoshi.course.dto.request.placement;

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
public class PlacementAnswerUpdateRequest {
    String answer;

    Boolean correct;

    Instant updatedAt = Instant.now();
}
