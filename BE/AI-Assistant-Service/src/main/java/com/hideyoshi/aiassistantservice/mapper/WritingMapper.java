package com.hideyoshi.aiassistantservice.mapper;

import com.hideyoshi.aiassistantservice.dto.request.WritingCreateRequest;
import com.hideyoshi.aiassistantservice.dto.request.WritingUpdateRequest;
import com.hideyoshi.aiassistantservice.dto.response.WritingResponse;
import com.hideyoshi.aiassistantservice.dto.response.WritingTurnResponse;
import com.hideyoshi.aiassistantservice.entity.Writing;
import com.hideyoshi.aiassistantservice.entity.WritingTurn;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface WritingMapper {

    WritingResponse toWritingResponse(Writing writing);

    Writing toWriting(WritingCreateRequest writingCreateRequest);

    void updateWritingFromWritingUpdateRequest(@MappingTarget Writing existingWriting, WritingUpdateRequest request);

    @Mapping(target = "userId", source = "user.id")
    @Mapping(target = "writingId", source = "writing.id")
    WritingTurnResponse toWritingTurnResponse(WritingTurn writingTurn);
}
