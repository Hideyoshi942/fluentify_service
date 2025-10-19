import httpClient from "../configurations/httpClient";
import { API_CONFIG } from "../configurations/configuration";

// Get all pronounce items for user
export const getAllPronounce = async () => {
    try {
        const response = await httpClient.speechVoiceServiceClient.get(API_CONFIG.PRONOUNCE_TASK_GET_ALL);
        return response.data;
    } catch (error) {
        console.error('Error getting all pronounce:', error);
        throw error;
    }
};

// Admin: get all pronounce items with pagination, sorting, and search
export const getAllPronounceAdmin = async (page = 0, size = 20, sort = 'createdAt', direction = 'desc', keyword = '') => {
    try {
        const params = new URLSearchParams({
            page: page.toString(),
            size: size.toString(),
            sort,
            direction,
            ...(keyword && { keyword })
        });

        const response = await httpClient.speechVoiceServiceClient.get(
            `${API_CONFIG.PRONOUNCE_TASK_GET_ALL_ADMIN}?${params.toString()}`
        );
        return response.data;
    } catch (error) {
        console.error('Error getting all pronounce admin:', error);
        throw error;
    }
};

// Get pronounce by ID
export const getPronounceById = async (id) => {
    try {
        const response = await httpClient.speechVoiceServiceClient.get(`${API_CONFIG.PRONOUNCE_TASK_GET_BY_ID}/${id}`);
        return response.data;
    } catch (error) {
        console.error('Error getting pronounce by ID:', error);
        throw error;
    }
};

// Create pronounce
export const createPronounce = async (pronounceData) => {
    try {
        const isFormData = typeof FormData !== 'undefined' && pronounceData instanceof FormData;
        const response = await httpClient.speechVoiceServiceClient.post(
            API_CONFIG.PRONOUNCE_TASK_CREATE,
            pronounceData,
            isFormData
                ? { headers: { 'Content-Type': 'multipart/form-data' } }
                : undefined
        );
        return response.data;
    } catch (error) {
        console.error('Error creating pronounce:', error);
        throw error;
    }
};

// Update pronounce
export const updatePronounce = async (id, pronounceData) => {
    try {
        const isFormData = typeof FormData !== 'undefined' && pronounceData instanceof FormData;
        const response = await httpClient.speechVoiceServiceClient.put(
            `${API_CONFIG.PRONOUNCE_TASK_UPDATE}/${id}`,
            pronounceData,
            isFormData
                ? { headers: { 'Content-Type': 'multipart/form-data' } }
                : undefined
        );
        return response.data;
    } catch (error) {
        console.error('Error updating pronounce:', error);
        throw error;
    }
};

// Delete pronounce
export const deletePronounce = async (id) => {
    try {
        const response = await httpClient.speechVoiceServiceClient.delete(`${API_CONFIG.PRONOUNCE_TASK_DELETE}/${id}`);
        return response.data;
    } catch (error) {
        console.error('Error deleting pronounce:', error);
        throw error;
    }
};

// Submit pronunciation for AI analysis
export const submitPronunciationToAI = async (pronounceTurnRequest) => {
    try {
        const formData = new FormData();
        formData.append('conversationId', pronounceTurnRequest.conversationId);
        if (pronounceTurnRequest.context) {
            formData.append('context', pronounceTurnRequest.context);
        }
        if (pronounceTurnRequest.userVoice) {
            // Ensure the file is sent as MP3
            formData.append('userVoice', pronounceTurnRequest.userVoice, 'pronunciation.mp3');
        }
        if (pronounceTurnRequest.expectedLanguage) {
            formData.append('expectedLanguage', pronounceTurnRequest.expectedLanguage);
        }
        if (pronounceTurnRequest.pronounceId) {
            formData.append('pronounceId', pronounceTurnRequest.pronounceId);
        }
        if (pronounceTurnRequest.speakingId) {
            formData.append('speakingId', pronounceTurnRequest.speakingId);
        }

        console.log('FormData contents:');
        for (let [key, value] of formData.entries()) {
            console.log(key, value);
        }

        const response = await httpClient.speechVoiceServiceClient.post(
            API_CONFIG.SPEAKING_PRONOUNCE_AI,
            formData,
            { 
                headers: { 
                    'Content-Type': 'multipart/form-data' 
                },
                timeout: 30000 // 30 seconds timeout for AI processing
            }
        );
        return response.data;
    } catch (error) {
        console.error('Error submitting pronunciation to AI:', error);
        throw error;
    }
};

// Get pronounce history
export const getPronounceHistory = async (speakingId) => {
    try {
        const response = await httpClient.speechVoiceServiceClient.get(
            `${API_CONFIG.PRONOUNCE_HISTORY}?speakingId=${speakingId}`
        );
        return response.data;
    } catch (error) {
        console.error('Error getting pronounce history:', error);
        throw error;
    }
};

// Get pronounce history by ID
export const getPronounceHistoryById = async (id) => {
    try {
        const response = await httpClient.speechVoiceServiceClient.get(
            `${API_CONFIG.PRONOUNCE_HISTORY_GET_BY_ID}/${id}`
        );
        return response.data;
    } catch (error) {
        console.error('Error getting pronounce history by ID:', error);
        throw error;
    }
};