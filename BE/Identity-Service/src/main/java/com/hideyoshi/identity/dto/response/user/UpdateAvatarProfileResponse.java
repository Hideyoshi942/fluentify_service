package com.hideyoshi.identity.dto.response.user;

import com.hideyoshi.identity.entity.auth.User;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.experimental.FieldDefaults;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class UpdateAvatarProfileResponse {
    User user;
    String avatarUrl;  // Đường dẫn ảnh đại diện người dùng
}
