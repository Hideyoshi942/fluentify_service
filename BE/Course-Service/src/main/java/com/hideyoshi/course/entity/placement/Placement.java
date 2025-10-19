package com.hideyoshi.course.entity.placement;

import com.hideyoshi.course.constant.Language;
import com.hideyoshi.course.constant.LevelTag;
import com.hideyoshi.course.constant.PlacementType;
import jakarta.persistence.CascadeType;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table(name = "placements")
@Entity
@FieldDefaults(level = AccessLevel.PRIVATE)
public class Placement {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    String id;

    String title;

    String description;

    Integer duration;

    @Enumerated(EnumType.STRING)
    LevelTag levelTag;

    @Enumerated(EnumType.STRING)
    Language language;

    @Enumerated(EnumType.STRING)
    PlacementType placementType;

    Instant createdAt;

    Instant updatedAt;

    @OneToMany(mappedBy = "placement", cascade = CascadeType.ALL, orphanRemoval = true)
    List<PlacementQuestion> questions = new ArrayList<>();
}
