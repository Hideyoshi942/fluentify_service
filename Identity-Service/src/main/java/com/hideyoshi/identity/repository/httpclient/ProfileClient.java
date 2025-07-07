package com.hideyoshi.identity.repository.httpclient;

import com.hideyoshi.identity.configuration.AuthenticationRequestInterceptor;
import com.hideyoshi.identity.dto.response.ApiResponse;
import com.hideyoshi.identity.dto.request.ProfileCreationRequest;
import com.hideyoshi.identity.dto.response.ProfileResponse;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;

@FeignClient(
        name = "profile-service",
        url = "${app.services.profile}",
        configuration = {AuthenticationRequestInterceptor.class})
public interface ProfileClient {
    @PostMapping(value = "/internal/users", produces = MediaType.APPLICATION_JSON_VALUE)
    ApiResponse<ProfileResponse> createProfile(@RequestBody ProfileCreationRequest request);
}
