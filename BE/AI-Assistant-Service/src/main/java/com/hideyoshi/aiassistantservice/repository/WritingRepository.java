package com.hideyoshi.aiassistantservice.repository;

import com.hideyoshi.aiassistantservice.entity.Writing;
import feign.Param;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface WritingRepository extends JpaRepository<Writing, String> {

    @Query("""
                SELECT w FROM Writing w
                WHERE (:keyword = '' OR
                      LOWER(w.title)       LIKE LOWER(CONCAT('%', :keyword, '%')) OR
                      LOWER(w.description) LIKE LOWER(CONCAT('%', :keyword, '%')) OR
                      LOWER(w.theme)       LIKE LOWER(CONCAT('%', :keyword, '%')))
            """)
    Page<Writing> findAllForAdmin(@Param("keyword") String keyword, Pageable pageable);

    List<Writing> findAllByUser_Id(String userId);

    List<Writing> findAllByTargetLanguage(String targetLanguage);
}
