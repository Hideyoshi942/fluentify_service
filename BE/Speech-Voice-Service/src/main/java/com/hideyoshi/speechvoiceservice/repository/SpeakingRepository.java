package com.hideyoshi.speechvoiceservice.repository;

import com.hideyoshi.speechvoiceservice.entity.Speaking;
import feign.Param;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;
import java.util.Optional;

public interface SpeakingRepository extends JpaRepository<Speaking, String> {
    List<Speaking> findAllByLevel(String proficiencyLevel);

    Optional<Speaking> findByContextAndTheme(String context, String theme);

    boolean existsByContextAndTheme(String context, String theme);

    @Query("""
                SELECT s FROM Speaking s
                WHERE (:keyword = '' OR
                LOWER(s.level) LIKE LOWER(CONCAT('%', :keyword, '%')) OR
                LOWER(s.context) LIKE LOWER(CONCAT('%', :keyword, '%')) OR
                LOWER(s.targetLanguage) LIKE LOWER(CONCAT('%', :keyword, '%')) OR
                LOWER(s.theme) LIKE LOWER(CONCAT('%', :keyword, '%')))
    """)
    Page<Speaking> findAllForAdmin(@Param("keyword") String keyword, Pageable pageable);

    List<Speaking> findAllByLevelAndTargetLanguage(String level, String targetLanguage);
}
