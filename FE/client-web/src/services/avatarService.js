import httpClient from "../configurations/httpClient";
import { API_CONFIG } from "../configurations/configuration";
import { getToken } from "../stores/localStorage";

// Private API: update avatar only (no personal information)
export const updateAvatar = async (file) => {
  try {
    const formData = new FormData();
    formData.append('avatar', file);

    const response = await httpClient.identityServiceClient.put(
      API_CONFIG.UPDATE_MY_PROFILE_AVATAR,
      formData,
      {
        headers: {
          'Authorization': `Bearer ${getToken()}`,
          'Content-Type': 'multipart/form-data'
        }
      }
    );

    return response.data;
  } catch (error) {
    console.error('Error updating avatar (private API):', error);
    throw error;
  }
}


