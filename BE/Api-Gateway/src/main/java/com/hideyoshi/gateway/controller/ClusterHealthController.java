package com.hideyoshi.gateway.controller;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatusCode;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.reactive.function.client.ClientResponse;
import org.springframework.web.reactive.function.client.WebClient;
import reactor.core.publisher.Flux;
import reactor.core.publisher.Mono;

import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/admin")
public class ClusterHealthController {

    private static final Logger log = LoggerFactory.getLogger(ClusterHealthController.class);

    // ====== CẤU HÌNH NGAY TẠI ĐÂY ======
    private static final int TIMEOUT_SECONDS = 5;

    /**
     * Khai báo URL /actuator/health đầy đủ cho từng service.
     * 3 service dưới đây có context-path: /identity, /notification, /course.
     * Gateway không có context-path.
     */
    private static final Map<String, String> SERVICES = new LinkedHashMap<>() {{
        put("identity",     "http://localhost:8081/identity/actuator/health");
        put("notification", "http://localhost:8082/notification/actuator/health");
        put("course",       "http://localhost:8083/course/actuator/health");
        put("ai-assistant", "http://localhost:8084/ai-assistant/actuator/health");
        put("speech-voice", "http://localhost:8085/speech-voice/actuator/health");
        put("gateway",      "http://localhost:8888/actuator/health");
    }};
    // ====================================

    private final WebClient http;

    public ClusterHealthController(WebClient.Builder builder) {
        this.http = builder.build();
    }

    /**
     * Trả về map<service, status>, ví dụ:
     * { "identity": "UP", "notification": "DOWN (404)", "course": "UP", "gateway": "UP" }
     */
    @GetMapping("/ping")
    public Mono<Map<String, String>> pingAll() {
        var timeout = Duration.ofSeconds(TIMEOUT_SECONDS);

        return Flux.fromIterable(SERVICES.entrySet())
                // concatMap để giữ nguyên thứ tự đã khai báo trong SERVICES
                .concatMap(e ->
                        http.get()
                                .uri(e.getValue())
                                .exchangeToMono(res -> handleResponse(e.getKey(), res))
                                .timeout(timeout)
                                .onErrorResume(ex -> {
                                    log.warn("Health check error for {}: {}", e.getKey(), ex.toString());
                                    return Mono.just("DOWN (" + ex.getClass().getSimpleName() + ")");
                                })
                                .map(status -> Map.entry(e.getKey(), status))
                )
                .collect(LinkedHashMap::new, (acc, kv) -> acc.put(kv.getKey(), kv.getValue()));
    }

    private Mono<String> handleResponse(String serviceName, ClientResponse res) {
        HttpStatusCode sc = res.statusCode();

        if (sc.is2xxSuccessful()) {
            // Body kiểu {"status":"UP", ...}
            return res.bodyToMono(Map.class)
                    .map(m -> String.valueOf(m.getOrDefault("status", "UNKNOWN")));
        } else {
            // Không 2xx: đọc body (nếu có) để log chẩn đoán, trả về mã status ngắn gọn
            return res.bodyToMono(String.class)
                    .defaultIfEmpty("")
                    .map(body -> {
                        log.warn("Health check {} returned {} body={}", serviceName, sc.value(), abbreviate(body, 200));
                        return "DOWN (" + sc.value() + ")";
                    });
        }
    }

    private static String abbreviate(String s, int max) {
        if (s == null) return "";
        return s.length() <= max ? s : s.substring(0, max) + "...";
    }
}
