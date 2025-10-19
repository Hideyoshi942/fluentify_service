package com.hideyoshi.identity.Utils.File;

import org.springframework.core.io.Resource;

public record FileData(String contentType, Resource resource) {}
