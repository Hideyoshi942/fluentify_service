package com.hideyoshi.course.repository.placement;

import com.hideyoshi.course.entity.placement.PlacementAttempt;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface PlacementAttemptRepository extends JpaRepository<PlacementAttempt, String> {
    Optional<PlacementAttempt> findByUser_Id(String userId);
}
