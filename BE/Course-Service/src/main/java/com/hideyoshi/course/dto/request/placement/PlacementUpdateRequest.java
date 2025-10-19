package com.hideyoshi.course.dto.request.placement;

import com.hideyoshi.course.constant.Language;
import com.hideyoshi.course.constant.LevelTag;
import com.hideyoshi.course.constant.PlacementType;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.Instant;


@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementUpdateRequest {
    String title;

    String description;

    Integer duration;

    LevelTag levelTag;

    Language language;

    PlacementType placementType;

    Instant updatedAt = Instant.now();
}
