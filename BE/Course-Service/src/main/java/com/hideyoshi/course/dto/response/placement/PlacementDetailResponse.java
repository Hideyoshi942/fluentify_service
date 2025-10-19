package com.hideyoshi.course.dto.response.placement;

import com.hideyoshi.course.constant.Skill;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.Instant;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementDetailResponse {
    String id;

    String attemptId;

    String userId;

    String placementQuestionId;

    String question;

    String placementAnswerId;

    String answered;

    String answerCorrect;

    Boolean correctAnswer;

    Skill skill;

    Instant createdAt;
}
