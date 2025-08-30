package com.hideyoshi.course.service;

import com.hideyoshi.course.entity.WebsocketSession;
import com.hideyoshi.course.repository.WebsocketSessionRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

@Service
@Slf4j
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
@RequiredArgsConstructor
public class WebsocketSessionService {
    WebsocketSessionRepository websocketSessionRepository;

    public WebsocketSession create(WebsocketSession websocketSession) {
        return  websocketSessionRepository.save(websocketSession);
    }

    public void deleteSession(String socketSessionId) {
        websocketSessionRepository.deleteBySocketSessionId(socketSessionId);
    }
}
