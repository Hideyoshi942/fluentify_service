package com.hideyoshi.speechvoiceservice;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.openfeign.EnableFeignClients;

@SpringBootApplication
@EnableFeignClients
public class SpeechVoiceServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(SpeechVoiceServiceApplication.class, args);
    }

}
