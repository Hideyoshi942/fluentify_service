package com.hideyoshi.speechvoiceservice.mapper;

import com.hideyoshi.speechvoiceservice.dto.request.SpeakingCreationRequest;
import com.hideyoshi.speechvoiceservice.dto.request.SpeakingUpdateRequest;
import com.hideyoshi.speechvoiceservice.dto.response.SpeakingHistoryResponse;
import com.hideyoshi.speechvoiceservice.dto.response.SpeakingResponse;
import com.hideyoshi.speechvoiceservice.entity.Speaking;
import com.hideyoshi.speechvoiceservice.entity.SpeakingTurn;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface SpeakingMapper {
    SpeakingResponse toSpeakingResponse(Speaking speaking);

    Speaking toSpeaking(SpeakingCreationRequest speakingCreationRequest);

    void updateSpeakingFromSpeakingUpdateRequest(@MappingTarget Speaking speaking, SpeakingUpdateRequest speakingUpdateRequest);

    @Mapping(target = "userId", source = "user.id")
    SpeakingHistoryResponse toSpeakingHistoryResponse(SpeakingTurn speakingTurn);
}
