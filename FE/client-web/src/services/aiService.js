import httpClient from "../configurations/httpClient";
import { API_CONFIG } from "../configurations/configuration";

// Writing Task APIs
export const getAllWritingTasks = async () => {
    try {
        const response = await httpClient.aiAssistantServiceClient.get(API_CONFIG.GET_ALL_WRITING_TASKS)
        return response.data
    } catch (error) {
        console.error('Error getting all writing tasks:', error)
        throw error
    }
}

export const getAllWritingTasksAdmin = async (page = 0, size = 20, sort = 'createdAt', direction = 'desc', keyword = '') => {
    try {
        const params = new URLSearchParams({
            page: page.toString(),
            size: size.toString(),
            sort,
            direction,
            ...(keyword && { keyword })
        })
        
        const response = await httpClient.aiAssistantServiceClient.get(`${API_CONFIG.GET_ALL_WRITING_TASKS_ADMIN}?${params}`)
        return response.data
    } catch (error) {
        console.error('Error getting all writing tasks admin:', error)
        throw error
    }
}

export const getWritingTaskById = async (taskId) => {
    try {
        const response = await httpClient.aiAssistantServiceClient.get(`${API_CONFIG.GET_WRITING_TASK_BY_ID}/${taskId}`)
        return response.data
    } catch (error) {
        console.error('Error getting writing task by ID:', error)
        throw error
    }
}

export const createWritingTask = async (theme, description, image, title, targetLanguage = null) => {
    try {
        const formData = new FormData()
        formData.append('theme', theme)
        formData.append('description', description)
        formData.append('title', title)
        if (targetLanguage) {
            formData.append('targetLanguage', targetLanguage)
        }
        if (image) {
            formData.append('image', image)
        }
        
        const response = await httpClient.aiAssistantServiceClient.post(API_CONFIG.CREATE_WRITING_TASK, formData, {
            headers: {
                'Content-Type': 'multipart/form-data'
            }
        })
        return response.data
    } catch (error) {
        console.error('Error creating writing task:', error)
        throw error
    }
}

export const deleteWritingTask = async (taskId) => {
    try {
        const response = await httpClient.aiAssistantServiceClient.delete(`${API_CONFIG.DELETE_WRITING_TASK}/${taskId}`)
        return response.data
    } catch (error) {
        console.error('Error deleting writing task:', error)
        throw error
    }
}

export const updateWritingTask = async (taskId, theme, description, image, title) => {
    try {
        const formData = new FormData()
        formData.append('theme', theme)
        formData.append('description', description)
        formData.append('title', title)
        if (image) {
            formData.append('image', image)
        }
        
        const response = await httpClient.aiAssistantServiceClient.put(`${API_CONFIG.UPDATE_WRITING_TASK}/${taskId}`, formData, {
            headers: {
                'Content-Type': 'multipart/form-data'
            }
        })
        return response.data
    } catch (error) {
        console.error('Error updating writing task:', error)
        throw error
    }
}

// AI Assistant Chat APIs
export const askAI = async (question, message, image = null, conversationId = null) => {
    try {
        const formData = new FormData()
        formData.append('question', question)
        formData.append('message', message)
        if (image) {
            formData.append('image', image)
        }
        if (conversationId) {
            formData.append('conversationId', conversationId)
        }
        
        const response = await httpClient.aiAssistantServiceClient.post(API_CONFIG.ASK_AI, formData, {
            headers: {
                'Content-Type': 'multipart/form-data'
            }
        })
        return response.data
    } catch (error) {
        console.error('Error asking AI:', error)
        throw error
    }
}

export const sendAIMessage = async (message, context = null) => {
    try {
        const requestData = {
            message,
            context
        }
        const response = await httpClient.aiAssistantServiceClient.post(API_CONFIG.AI_ASSISTANT_CHAT, requestData)
        return response.data
    } catch (error) {
        console.error('Error sending AI message:', error)
        throw error
    }
}

export const submitWriting = async (question, message, image = null, conversationId = null, writingId = null) => {
    try {
        const formData = new FormData()
        formData.append('question', question)
        formData.append('message', message)
        if (image) {
            formData.append('image', image)
        }
        if (conversationId) {
            formData.append('conversationId', conversationId)
        }
        if (writingId) {
            formData.append('writingId', writingId)
        }
        
        const response = await httpClient.aiAssistantServiceClient.post(API_CONFIG.SUBMIT_WRITING, formData, {
            headers: {
                'Content-Type': 'multipart/form-data'
            }
        })
        return response.data
    } catch (error) {
        console.error('Error submitting writing:', error)
        throw error
    }
}

export const sendAIMessageWithImage = async (message, image, context = null) => {
    try {
        const formData = new FormData()
        formData.append('message', message)
        if (image) {
            formData.append('image', image)
        }
        if (context) {
            formData.append('context', JSON.stringify(context))
        }
        
        const response = await httpClient.aiAssistantServiceClient.post(API_CONFIG.AI_ASSISTANT_CHAT_WITH_IMAGE, formData, {
            headers: {
                'Content-Type': 'multipart/form-data'
            }
        })
        return response.data
    } catch (error) {
        console.error('Error sending AI message with image:', error)
        throw error
    }
}

export const getWritingHistory = async (writingId) => {
    try {
        const response = await httpClient.aiAssistantServiceClient.get(`${API_CONFIG.GET_WRITING_HISTORY}?writingId=${writingId}`)
        return response.data
    } catch (error) {
        console.error('Error getting writing history:', error)
        throw error
    }
}

export const getWritingHistoryById = async (turnId) => {
    try {
        const response = await httpClient.aiAssistantServiceClient.get(`${API_CONFIG.GET_WRITING_HISTORY_BY_ID}/${turnId}`)
        return response.data
    } catch (error) {
        console.error('Error getting writing history by ID:', error)
        throw error
    }
}