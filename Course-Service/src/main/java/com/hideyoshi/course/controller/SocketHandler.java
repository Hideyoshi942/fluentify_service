package com.hideyoshi.course.controller;

import com.corundumstudio.socketio.SocketIOClient;
import com.corundumstudio.socketio.SocketIOServer;
import com.corundumstudio.socketio.annotation.OnConnect;
import com.corundumstudio.socketio.annotation.OnDisconnect;
import com.corundumstudio.socketio.annotation.OnEvent;
import com.hideyoshi.course.dto.request.auth.IntrospectRequest;
import com.hideyoshi.course.entity.WebsocketSession;
import com.hideyoshi.course.service.IdentityService;
import com.hideyoshi.course.service.WebsocketSessionService;
import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;

@Slf4j
@Component
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class SocketHandler {
    SocketIOServer socketIOServer;
    IdentityService identityService;
    WebsocketSessionService websocketSessionService;

    @OnConnect
    public void clientConnected(SocketIOClient client){
        // Get Token form request param
        String token =  client.getHandshakeData().getSingleUrlParam("token");

        // Verify token
        var introspectResponse = identityService.introspect(IntrospectRequest.builder().token(token).build());

        // If the token is invalid, disconnect the client
        if(!introspectResponse.isValid()){
            client.disconnect();
            return;
        }

        log.info("Client connected: " + client.getSessionId());
        // Persist webSocketSession
        WebsocketSession websocketSession = WebsocketSession.builder()
                .userId(introspectResponse.getUserId())
                .socketSessionId(client.getSessionId().toString())
                .createdAt(LocalDateTime.now())
                .build();

        websocketSession = websocketSessionService.create(websocketSession);
        log.info("Websocket session created: " + websocketSession.getId());
    }

    @OnDisconnect
    public void clientDisconnected(SocketIOClient client){
        log.info("Client disconnected: " + client.getSessionId());
        websocketSessionService.deleteSession(client.getSessionId().toString());
    }

    @PostConstruct
    public void startServer(){
        socketIOServer.start();
        socketIOServer.addListeners(this);
        log.info("SocketIO Server started on port 8099");
    }

    @PreDestroy
    public void stopServer(){
        socketIOServer.stop();
        log.info("SocketIO Server stopped");
    }
}
