package com.hideyoshi.course.repository.placement;

import com.hideyoshi.course.dto.request.placement.PlacementAnswerCreationRequest;
import com.hideyoshi.course.dto.request.placement.PlacementAnswerUpdateRequest;
import com.hideyoshi.course.dto.response.placement.PlacementAnswerResponse;
import com.hideyoshi.course.entity.placement.PlacementAnswer;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface PlacementAnswerRepository extends JpaRepository<PlacementAnswer, String> {
    List<PlacementAnswer> findByQuestion_Id(String questionId);

    List<PlacementAnswer> findAllByQuestion_Id(String id);
}
