package com.hideyoshi.aiassistantservice.utils.File;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

@Setter
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table(name = "FILE_MANAGEMENT")
@FieldDefaults(level = AccessLevel.PRIVATE)
@Entity
public class FileManagement {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    String id;
    String name;
    String ownerId;
    String contentType;
    long size;
    String md5Checksum;
    String path;
}
