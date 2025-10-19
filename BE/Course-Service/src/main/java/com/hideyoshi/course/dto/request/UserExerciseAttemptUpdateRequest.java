package com.hideyoshi.course.dto.request;

import com.hideyoshi.course.constant.AttemptStatus;
import com.hideyoshi.course.entity.Exercise;
import com.hideyoshi.course.entity.User;
import jakarta.persistence.Column;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.LocalDateTime;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class UserExerciseAttemptUpdateRequest {
    LocalDateTime submittedAt;

    Integer rawScore;

    Integer durationSec;
}
