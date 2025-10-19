import axios from "axios";
import { CONFIG } from "./configuration";
import { getToken, setToken } from "../stores/localStorage";
import { API_CONFIG } from "./configuration";
import { handleLogoutAndRedirect } from "../utils/authUtils";

// Hàm tạo Axios instance để tái sử dụng
const createServiceClient = (baseURL) => {
  if (!baseURL) {
    throw new Error(`Missing baseURL configuration`);
  }

  const client = axios.create({
    baseURL,
    timeout: 30000,
    headers: {
      "Content-Type": "application/json",
    },
    withCredentials: true,
  });

  // Thêm request interceptor để gắn token
  client.interceptors.request.use(
    (config) => {
      const token = getToken();
      if (token) {
        config.headers.Authorization = `Bearer ${token}`;
      }
      return config;
    },
    (error) => Promise.reject(error)
  );

  // Thêm response interceptor để xử lý lỗi
  let isRefreshing = false;
  let pendingRequestsQueue = [];

  const processQueue = (error, token = null) => {
    pendingRequestsQueue.forEach((prom) => {
      if (error) {
        prom.reject(error);
      } else {
        prom.resolve(token);
      }
    });
    pendingRequestsQueue = [];
  };

  client.interceptors.response.use(
    (response) => response,
    async (error) => {
      const originalRequest = error.config;
      if (error.response?.status !== 401 || originalRequest._retry) {
        return Promise.reject(error);
      }

      originalRequest._retry = true;

      try {
        if (isRefreshing) {
          const newToken = await new Promise((resolve, reject) => {
            pendingRequestsQueue.push({ resolve, reject });
          });
          if (newToken) {
            originalRequest.headers.Authorization = `Bearer ${newToken}`;
          }
          return client(originalRequest);
        }

        isRefreshing = true;

        const currentToken = getToken();
        if (!currentToken) {
          processQueue(new Error('No token'));
          handleLogoutAndRedirect();
          isRefreshing = false;
          return Promise.reject(error);
        }

        const introspectResp = await axios.post(`${baseURL}${API_CONFIG.IS_VALID_TOKEN}`, { token: currentToken }, { withCredentials: true }).catch(() => ({ data: {} }));
        const isValid = introspectResp?.data?.result?.valid ?? introspectResp?.data?.valid ?? false;

        if (!isValid) {
          const refreshResp = await axios.post(`${baseURL}${API_CONFIG.REFRESH_TOKEN}`, { token: currentToken }, { withCredentials: true }).catch((e) => {
            return { data: {} };
          });
          const newAccessToken = refreshResp?.data?.result?.token || refreshResp?.data?.result?.accessToken;
          if (!newAccessToken) {
            processQueue(new Error('No new token'));
            handleLogoutAndRedirect();
            isRefreshing = false;
            return Promise.reject(error);
          }
          setToken(newAccessToken);
          processQueue(null, newAccessToken);
          originalRequest.headers.Authorization = `Bearer ${newAccessToken}`;
          return client(originalRequest);
        }

        processQueue(new Error('Unauthorized'));
        isRefreshing = false;
        handleLogoutAndRedirect();
        return Promise.reject(error);
      } catch (err) {
        processQueue(err || error);
        handleLogoutAndRedirect();
        isRefreshing = false;
        return Promise.reject(err || error);
      }
    }
  );

  return client;
};



// Kiểm tra CONFIG
const requiredConfigs = [
  "IDENTITY_API_GATEWAY",
  "NOTIFICATION_API_GATEWAY",
  "COURSE_API_GATEWAY",
  "AI_ASSISTANT_API_GATEWAY",
  "SPEECH_VOICE_API_GATEWAY",
];
requiredConfigs.forEach((key) => {
  if (!CONFIG[key]) {
    throw new Error(`Missing configuration for ${key}`);
  }
});

// Tạo các service client
export const identityServiceClient = createServiceClient(
  CONFIG.IDENTITY_API_GATEWAY
);
export const notificationServiceClient = createServiceClient(
  CONFIG.NOTIFICATION_API_GATEWAY
);
export const courseServiceClient = createServiceClient(
  CONFIG.COURSE_API_GATEWAY
);
export const aiAssistantServiceClient = createServiceClient(
  CONFIG.AI_ASSISTANT_API_GATEWAY
);
export const speechVoiceServiceClient = createServiceClient(
  CONFIG.SPEECH_VOICE_API_GATEWAY
);

// Chỉ xuất default cho thống nhất
const httpClients = {
  identityServiceClient,
  notificationServiceClient,
  courseServiceClient,
  aiAssistantServiceClient,
  speechVoiceServiceClient,
};

export default httpClients;
