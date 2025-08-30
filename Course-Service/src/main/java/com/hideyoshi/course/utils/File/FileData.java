package com.hideyoshi.course.utils.File;

import org.springframework.core.io.Resource;

public record FileData(String contentType, Resource resource) {}
