package com.hideyoshi.speechvoiceservice.configuration;

import com.hideyoshi.speechvoiceservice.exception.GlobalErrorHandler;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.function.RouterFunction;
import org.springframework.web.servlet.function.ServerResponse;

import static org.springframework.web.servlet.function.RouterFunctions.route;

@Configuration(proxyBeanMethods = false)
public class RouterConfiguartion {

    @Bean
    public RouterFunction<ServerResponse> customerRouter(SpeechHandler speechHandler) {
        return route()
                .path("/api/openai/whisper", builder -> builder.POST(speechHandler::transcription)).filter(new GlobalErrorHandler()).build();
    }
}
