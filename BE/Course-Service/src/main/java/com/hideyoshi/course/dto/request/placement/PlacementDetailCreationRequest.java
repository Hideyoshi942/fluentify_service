package com.hideyoshi.course.dto.request.placement;

import com.hideyoshi.course.constant.Skill;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;


@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementDetailCreationRequest {
    String attemptId;

    String userId;

    String placementQuestionId;

    String question;

    String placementAnswerId;

    String answered;

    String answerCorrect;

    Boolean correctAnswer;

    Skill skill;
}
