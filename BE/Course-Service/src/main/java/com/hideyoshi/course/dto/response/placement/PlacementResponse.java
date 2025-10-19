package com.hideyoshi.course.dto.response.placement;

import com.hideyoshi.course.constant.Language;
import com.hideyoshi.course.constant.LevelTag;
import com.hideyoshi.course.constant.PlacementType;
import com.hideyoshi.course.entity.placement.PlacementQuestion;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.Instant;
import java.util.List;

@Getter
@Setter
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementResponse {
    String id;

    String title;

    String description;

    Integer duration;

    LevelTag levelTag;

    Language language;

    PlacementType placementType;

    Instant createdAt;

    Instant updatedAt;

    List<PlacementQuestionResponse> questions;
}
