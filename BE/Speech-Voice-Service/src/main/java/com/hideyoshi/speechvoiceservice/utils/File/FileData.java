package com.hideyoshi.speechvoiceservice.utils.File;

import org.springframework.core.io.Resource;

public record FileData(String contentType, Resource resource) {}
