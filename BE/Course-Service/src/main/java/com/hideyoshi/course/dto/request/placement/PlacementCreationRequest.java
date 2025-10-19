package com.hideyoshi.course.dto.request.placement;

import com.hideyoshi.course.constant.Language;
import com.hideyoshi.course.constant.LevelTag;
import com.hideyoshi.course.constant.PlacementType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.Instant;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementCreationRequest {
    @NotBlank(message = "Title is required")
    String title;

    String description;

    Integer duration;

    LevelTag levelTag;

    @NotNull(message = "Language is required")
    Language language;

    @NotNull(message = "Placement type is required")
    PlacementType placementType;

    Instant createdAt = Instant.now();
}
