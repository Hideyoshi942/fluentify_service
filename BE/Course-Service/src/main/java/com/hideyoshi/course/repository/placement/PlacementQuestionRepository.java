package com.hideyoshi.course.repository.placement;

import com.hideyoshi.course.entity.placement.PlacementQuestion;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.Optional;


public interface PlacementQuestionRepository extends JpaRepository<PlacementQuestion, String> {

    @Query("""
        SELECT pq FROM PlacementQuestion pq
        WHERE LOWER(pq.stem) LIKE LOWER(CONCAT('%', :keyword, '%'))
    """)
    Page<PlacementQuestion> findAllPlacementQuestion(String keyword, Pageable pageable);

    Optional<PlacementQuestion> findByStem(String stem);

    boolean existsByStem(String stem);
}
