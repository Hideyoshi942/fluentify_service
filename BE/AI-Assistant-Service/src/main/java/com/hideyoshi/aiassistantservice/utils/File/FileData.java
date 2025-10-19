package com.hideyoshi.aiassistantservice.utils.File;

import org.springframework.core.io.Resource;

public record FileData(String contentType, Resource resource) {}
