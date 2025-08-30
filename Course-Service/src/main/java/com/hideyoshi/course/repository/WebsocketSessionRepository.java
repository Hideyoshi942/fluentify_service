package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.WebsocketSession;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface WebsocketSessionRepository extends JpaRepository<WebsocketSession, String> {

    void deleteBySocketSessionId(String socketSessionId);
}
