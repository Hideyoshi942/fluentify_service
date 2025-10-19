import httpClient from "../configurations/httpClient";
import { API_CONFIG } from "../configurations/configuration";

// Speaking chat with AI (JSON payload: ChatRequest)
export const speakingChatWithAI = async (request) => {
    try {
        const response = await httpClient.speechVoiceServiceClient.post(
            API_CONFIG.SPEAKING_CHAT_WITH_AI,
            request
        );
        return response.data;
    } catch (error) {
        console.error('Error chatting with AI (speaking):', error);
        throw error;
    }
};

// Speaking with AI (supports JSON or FormData payloads)
export const speakingWithAI = async (payload) => {
    try {
        const isFormData = typeof FormData !== 'undefined' && payload instanceof FormData;
        const response = await httpClient.speechVoiceServiceClient.post(
            API_CONFIG.SPEAKING_WITH_AI,
            payload,
            isFormData
                ? { headers: { 'Content-Type': 'multipart/form-data' } }
                : undefined
        );
        return response.data;
    } catch (error) {
        console.error('Error speaking with AI:', error);
        throw error;
    }
};

// Admin: get all speaking items with pagination, sorting, and search
export const getAllSpeakingAdmin = async (page = 0, size = 20, sort = 'createdAt', direction = 'desc', keyword = '') => {
    try {
        const params = new URLSearchParams({
            page: page.toString(),
            size: size.toString(),
            sort,
            direction,
            ...(keyword && { keyword })
        });
        const response = await httpClient.speechVoiceServiceClient.get(`${API_CONFIG.SPEAKING_GET_ALL_ADMIN}?${params}`);
        return response.data;
    } catch (error) {
        console.error('Error getting admin speaking list:', error);
        throw error;
    }
};

// User: get all speaking items (optional request with toQueryParams)
export const getAllSpeakingUser = async (request = null) => {
    try {
        let url = API_CONFIG.SPEAKING_GET_ALL_USER;
        if (request && typeof request.toQueryParams === 'function') {
            const qp = request.toQueryParams();
            if (qp) url += `?${qp}`;
        }
        const response = await httpClient.speechVoiceServiceClient.get(url);
        return response.data;
    } catch (error) {
        console.error('Error getting user speaking list:', error);
        throw error;
    }
};

// Get speaking detail by id (user scope)
export const getSpeakingById = async (id) => {
    try {
        const response = await httpClient.speechVoiceServiceClient.get(`${API_CONFIG.SPEAKING_GET_BY_ID}/${encodeURIComponent(id)}`);
        return response.data;
    } catch (error) {
        console.error('Error getting speaking by id:', error);
        throw error;
    }
};

// Create speaking item (supports JSON or FormData)
export const createSpeaking = async (data) => {
    try {
        const isFormData = typeof FormData !== 'undefined' && data instanceof FormData;
        const response = await httpClient.speechVoiceServiceClient.post(
            API_CONFIG.SPEAKING_CREATE,
            data,
            isFormData
                ? { headers: { 'Content-Type': 'multipart/form-data' } }
                : undefined
        );
        return response.data;
    } catch (error) {
        console.error('Error creating speaking item:', error);
        throw error;
    }
};

// Update speaking item by id (supports JSON or FormData body)
export const updateSpeaking = async (id, data) => {
    try {
        const isFormData = typeof FormData !== 'undefined' && data instanceof FormData;
        const response = await httpClient.speechVoiceServiceClient.put(
            `${API_CONFIG.SPEAKING_UPDATE}/${encodeURIComponent(id)}`,
            data,
            isFormData
                ? { headers: { 'Content-Type': 'multipart/form-data' } }
                : undefined
        );
        return response.data;
    } catch (error) {
        console.error('Error updating speaking item:', error);
        throw error;
    }
};

// Delete speaking item by id
export const deleteSpeaking = async (id) => {
    try {
        const response = await httpClient.speechVoiceServiceClient.delete(
            `${API_CONFIG.SPEAKING_DELETE}/${encodeURIComponent(id)}`
        );
        return response.data;
    } catch (error) {
        console.error('Error deleting speaking item:', error);
        throw error;
    }
};

// Get speaking history for user
export const getSpeakingHistory = async (speakingId) => {
    try {
        const response = await httpClient.speechVoiceServiceClient.get(`${API_CONFIG.SPEAKING_HISTORY}?speakingId=${encodeURIComponent(speakingId)}`);
        return response.data;
    } catch (error) {
        console.error('Error getting speaking history:', error);
        throw error;
    }
};

// Get speaking history detail by id
export const getSpeakingHistoryById = async (id) => {
    try {
        const response = await httpClient.speechVoiceServiceClient.get(`${API_CONFIG.SPEAKING_HISTORY_GET_BY_ID}/${encodeURIComponent(id)}`);
        return response.data;
    } catch (error) {
        console.error('Error getting speaking history by id:', error);
        throw error;
    }
};


