package com.hideyoshi.course.repository.placement;

import com.hideyoshi.course.entity.placement.PlacementDetail;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface PlacementDetailRepository extends JpaRepository<PlacementDetail, String> {
    List<PlacementDetail> findByAttempt_User_Id(String userId);
}
