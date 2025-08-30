package com.hideyoshi.course.service;

import com.hideyoshi.course.dto.request.auth.IntrospectRequest;
import com.hideyoshi.course.dto.response.auth.IntrospectResponse;
import com.hideyoshi.course.repository.httpClient.IdentityClient;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Objects;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class IdentityService {
    IdentityClient identityClient;

    public IntrospectResponse introspect(IntrospectRequest request){
        try {
            var result = identityClient.introspect(request).getResult();
            if (Objects.isNull(result)) {
                return IntrospectResponse.builder().valid(false).build();
            }
            return result;
        } catch (Exception ex) {
            log.error("Error introspect", ex);
            return IntrospectResponse.builder().valid(false).build();
        }
    }
}
