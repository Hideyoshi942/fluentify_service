package com.hideyoshi.speechvoiceservice.repository;

import com.hideyoshi.speechvoiceservice.entity.Pronounce;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface PronounceRepository extends JpaRepository<Pronounce, String> {
    @Query(
            """
                    SELECT p FROM Pronounce p
                    WHERE (:keyword = '' OR
                    LOWER(p.text) LIKE LOWER(CONCAT('%', :keyword, '%')) OR
                    LOWER(p.level) LIKE LOWER(CONCAT('%', :keyword, '%')) OR
                    LOWER(p.language) LIKE LOWER(CONCAT('%', :keyword, '%')) OR
                    LOWER(p.mean) LIKE LOWER(CONCAT('%', :keyword, '%')) OR
                    LOWER(p.transcription) LIKE LOWER(CONCAT('%', :keyword, '%')))
                    """
    )
    Page<Pronounce> findAllForAdmin(String keyword, Pageable pageable);

    boolean existsByText(String text);

    List<Pronounce> findAllByLanguageAndLevel(String language, String level);
}
