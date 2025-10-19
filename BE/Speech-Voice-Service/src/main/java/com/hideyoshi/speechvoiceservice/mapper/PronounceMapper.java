package com.hideyoshi.speechvoiceservice.mapper;

import com.hideyoshi.speechvoiceservice.dto.request.PronounceCreationRequest;
import com.hideyoshi.speechvoiceservice.dto.request.PronounceUpdateRequest;
import com.hideyoshi.speechvoiceservice.dto.response.PronounceResponse;
import com.hideyoshi.speechvoiceservice.dto.response.SpeakingHistoryResponse;
import com.hideyoshi.speechvoiceservice.entity.Pronounce;
import com.hideyoshi.speechvoiceservice.entity.SpeakingTurn;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface PronounceMapper {
    PronounceResponse toPronounceResponse(Pronounce pronounce);

    Pronounce toPronounce(PronounceCreationRequest request);

    void updatePronounceFromRequest(PronounceUpdateRequest request, @MappingTarget Pronounce pronounce);

    @Mapping(target = "userId", source = "user.id")
    SpeakingHistoryResponse toSpeakingHistoryResponse(SpeakingTurn speakingTurn);
}
