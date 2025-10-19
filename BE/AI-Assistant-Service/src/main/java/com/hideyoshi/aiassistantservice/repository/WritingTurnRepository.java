package com.hideyoshi.aiassistantservice.repository;

import com.hideyoshi.aiassistantservice.entity.WritingTurn;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface WritingTurnRepository extends JpaRepository<WritingTurn, String>
{
    List<WritingTurn> findAllByUser_Id(String userId);

    List<WritingTurn> findAllByUser_IdAndWriting_Id(String userId, String writingId);
}
