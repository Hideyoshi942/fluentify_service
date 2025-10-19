package com.hideyoshi.notification.repository.httpclient;

import com.hideyoshi.notification.configuration.AuthenticationRequestInterceptor;
import com.hideyoshi.notification.dto.response.ApiResponse;
import com.hideyoshi.notification.dto.response.UserResponse;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;

import java.util.List;

@FeignClient(
        name = "identity-service",
        url = "${app.services.identity}",
        configuration = {AuthenticationRequestInterceptor.class})
public interface IdentityClient {
    @GetMapping(value = "/profile/my-profile", produces = MediaType.APPLICATION_JSON_VALUE)
    ApiResponse<List<UserResponse>> getUsers();
}
