package com.hideyoshi.speechvoiceservice.repository;

import com.hideyoshi.speechvoiceservice.entity.SpeakingTurn;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface SpeakingTurnRepository extends JpaRepository<SpeakingTurn, String> {

    List<SpeakingTurn> findBySpeakingId(String speakingId);

    List<SpeakingTurn> findAllBySpeakingId(String speakingId);
}
