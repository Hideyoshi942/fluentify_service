package com.hideyoshi.aiassistantservice.repository.httpClient;

import com.hideyoshi.aiassistantservice.configuration.AuthenticationRequestInterceptor;
import com.hideyoshi.aiassistantservice.dto.request.auth.IntrospectRequest;
import com.hideyoshi.aiassistantservice.dto.request.user.UpdateUserProfileRequest;
import com.hideyoshi.aiassistantservice.dto.response.ApiResponse;
import com.hideyoshi.aiassistantservice.dto.response.auth.IntrospectResponse;
import com.hideyoshi.aiassistantservice.dto.response.user.UserProfileResponse;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;

@FeignClient(
        name = "identity-service",
        url = "${app.services.identity}",
        configuration = {AuthenticationRequestInterceptor.class})
public interface IdentityClient {
    @GetMapping(value = "/profile/my-profile", produces = MediaType.APPLICATION_JSON_VALUE)
    ApiResponse<UserProfileResponse> getMyProfile();

    @PutMapping(value = "profile/update", produces = MediaType.APPLICATION_JSON_VALUE)
    ApiResponse<UserProfileResponse> updateUserProfile(@RequestBody UpdateUserProfileRequest request);

    @PostMapping(value = "/auth/introspect", produces = MediaType.APPLICATION_JSON_VALUE)
    ApiResponse<IntrospectResponse> introspect(@RequestBody IntrospectRequest request);
}
