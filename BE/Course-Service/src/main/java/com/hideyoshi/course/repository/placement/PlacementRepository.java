package com.hideyoshi.course.repository.placement;

import com.hideyoshi.course.constant.Language;
import com.hideyoshi.course.constant.LevelTag;
import com.hideyoshi.course.constant.PlacementType;
import com.hideyoshi.course.entity.placement.Placement;
import feign.Param;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;
import java.util.Optional;

public interface PlacementRepository extends JpaRepository<Placement, String> {
    @Query("""
            SELECT p
            FROM Placement p
            WHERE (:keyword IS NULL OR :keyword = '')
               OR LOWER(p.title)       LIKE LOWER(CONCAT('%', :keyword, '%'))
               OR LOWER(p.description) LIKE LOWER(CONCAT('%', :keyword, '%'))
            """)
    Page<Placement> findAllPlacement(@Param("keyword") String keyword, Pageable pageable);

    boolean existsByTitle(String title);

    @Query(value = """
              SELECT *
              FROM placements p
              WHERE p.placement_type = :type
                AND (:language IS NULL OR LOWER(p.language) LIKE LOWER(CONCAT('%', :language, '%')))
              ORDER BY RAND()
              LIMIT 1
            """, nativeQuery = true)
    Optional<Placement> pickOneRandomMySql(@Param("type") String type,
                                           @Param("language") String language);

    @Query("""
                SELECT p FROM Placement p
                WHERE p.placementType = :type
                  AND p.id IN (
                    SELECT MIN(p2.id)
                    FROM Placement p2
                    WHERE p2.placementType = :type
                    GROUP BY p2.language
                  )
                ORDER BY p.language
            """)
    List<Placement> findOnePerLanguage(@Param("type") PlacementType type);

    List<Placement> findByLanguageAndLevelTag(Language language, LevelTag levelTag);
}
