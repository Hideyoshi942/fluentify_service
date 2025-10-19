import httpClient from "../configurations/httpClient";
import { API_CONFIG } from "../configurations/configuration";

export const getPlacementListForUser = async () => {
    try {
        const response = await httpClient.courseServiceClient.get(API_CONFIG.PLACEMENT_GET_LIST_FOR_USER);
        return response.data;
    } catch (error) {
        console.error("Error getting placement list for user:", error);
        throw error;
    }
}

export const getPlacementById = async (placementId) => {
    try {
        const response = await httpClient.courseServiceClient.get(`${API_CONFIG.PLACEMENT_GET_BY_ID}/${placementId}`);
        return response.data;
    } catch (error) {
        console.error("Error getting placement by ID:", error);
        throw error;
    }
}

// Alias with expected name in admin detail page
export const getPlacementTestById = async (placementId) => {
    return await getPlacementById(placementId)
}

export const getPlacementTypeTest = async () => {
    try {
        const response = await httpClient.courseServiceClient.get(`${API_CONFIG.PLACEMENT_GET_TYPE_TEST}`);
        return response.data;
    } catch (error) {
        console.error("Error getting placement type test:", error);
        throw error;
    }
}

export const getFirstPlacementTest = async (language) => {
    try {
        const response = await httpClient.courseServiceClient.get(`${API_CONFIG.PLACEMENT_GET_FIRST_TEST}?${language}`);
        return response.data;
    } catch (error) {
        console.error("Error getting first placement test:", error);
        throw error;
    }
}

export const getPlacementTestsAdmin = async () => {
    try {
        const response = await httpClient.courseServiceClient.get(API_CONFIG.PLACEMENT_GET_PAGE_ALL);
        return response.data;
    } catch (error) {
        console.error("Error getting placement tests for admin:", error);
        throw error;
    }
}

export const createPlacementTest = async (placementData) => {
    try {
        const response = await httpClient.courseServiceClient.post(API_CONFIG.PLACEMENT_CREATE, placementData);
        return response.data;
    } catch (error) {
        console.error("Error creating placement test:", error);
        throw error;
    }
}

export const updatePlacementTest = async (placementId, placementData) => {
    try {
        const response = await httpClient.courseServiceClient.put(`${API_CONFIG.PLACEMENT_UPDATE}/${placementId}`, placementData);
        return response.data;
    } catch (error) {
        console.error("Error updating placement test:", error);
        throw error;
    }
}

export const deletePlacementTest = async (placementId) => {
    try {
        const response = await httpClient.courseServiceClient.delete(`${API_CONFIG.PLACEMENT_DELETE}/${placementId}`);
        return response.data;
    } catch (error) {
        console.error("Error deleting placement test:", error);
        throw error;
    }
}

// Placement Attempt APIs
export const createPlacementAttempt = async (attemptData) => {
    try {
        const response = await httpClient.courseServiceClient.post(API_CONFIG.PLACEMENT_ATTEMPT_CREATE, attemptData);
        return response.data;
    } catch (error) {
        console.error("Error creating placement attempt:", error);
        throw error;
    }
}

export const updatePlacementAttempt = async (id, attemptData) => {
    try {
        const response = await httpClient.courseServiceClient.put(`${API_CONFIG.PLACEMENT_ATTEMPT_UPDATE}/${id}`, attemptData);
        return response.data;
    } catch (error) {
        console.error("Error updating placement attempt:", error);
        throw error;
    }
}

// Placement Detail APIs
export const createPlacementDetail = async (detailData) => {
    try {
        const response = await httpClient.courseServiceClient.post(API_CONFIG.PLACEMENT_DETAIL_CREATE, detailData);
        return response.data;
    } catch (error) {
        console.error("Error creating placement detail:", error);
        throw error;
    }
}

// Placement Question APIs
export const createPlacementQuestion = async (formData) => {
    try {
        const response = await httpClient.courseServiceClient.post(
            API_CONFIG.PLACEMENT_QUESTION_CREATE,
            formData,
            { headers: { 'Content-Type': 'multipart/form-data' } }
        )
        return response.data
    } catch (error) {
        console.error('Error creating placement question:', error)
        throw error
    }
}

export const updatePlacementQuestion = async (questionId, formData) => {
    try {
        const response = await httpClient.courseServiceClient.put(
            `${API_CONFIG.PLACEMENT_QUESTION_UPDATE}/${questionId}`,
            formData,
            { headers: { 'Content-Type': 'multipart/form-data' } }
        )
        return response.data
    } catch (error) {
        console.error('Error updating placement question:', error)
        throw error
    }
}

export const deletePlacementQuestion = async (questionId) => {
    try {
        const response = await httpClient.courseServiceClient.delete(
            `${API_CONFIG.PLACEMENT_QUESTION_DELETE}/${questionId}`
        )
        return response.data
    } catch (error) {
        console.error('Error deleting placement question:', error)
        throw error
    }
}

export const importPlacementQuestions = async (formData) => {
    try {
        const response = await httpClient.courseServiceClient.post(
            API_CONFIG.PLACEMENT_QUESTION_CREATE_IMPORT,
            formData,
            { headers: { 'Content-Type': 'multipart/form-data' } }
        )
        return response.data
    } catch (error) {
        console.error('Error importing placement questions:', error)
        throw error
    }
}

// Placement Answer APIs
export const createPlacementAnswer = async (payload) => {
    try {
        const response = await httpClient.courseServiceClient.post(
            API_CONFIG.PLACEMENT_ANSWER_CREATE,
            payload
        )
        return response.data
    } catch (error) {
        console.error('Error creating placement answer:', error)
        throw error
    }
}

export const updatePlacementAnswer = async (answerId, payload) => {
    try {
        const response = await httpClient.courseServiceClient.put(
            `${API_CONFIG.PLACEMENT_ANSWER_UPDATE}/${answerId}`,
            payload
        )
        return response.data
    } catch (error) {
        console.error('Error updating placement answer:', error)
        throw error
    }
}

export const deletePlacementAnswer = async (answerId) => {
    try {
        const response = await httpClient.courseServiceClient.delete(
            `${API_CONFIG.PLACEMENT_ANSWER_DELETE}/${answerId}`
        )
        return response.data
    } catch (error) {
        console.error('Error deleting placement answer:', error)
        throw error
    }
}

export const importPlacementAnswers = async (formData) => {
    try {
        const response = await httpClient.courseServiceClient.post(
            API_CONFIG.PLACEMENT_ANSWER_CREATE_IMPORT,
            formData,
            { headers: { 'Content-Type': 'multipart/form-data' } }
        )
        return response.data
    } catch (error) {
        console.error('Error importing placement answers:', error)
        throw error
    }
}