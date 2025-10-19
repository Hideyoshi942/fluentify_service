// services/aiAssistantService.js
import httpClient from "../configurations/httpClient";
import { CONFIG } from "../configurations/configuration";
import { getToken } from "../stores/localStorage";

/* ====== Types ====== */
export const ChatRequest = {
  conversationId: '',
  context: '',
  message: ''
}

export const ChatWithImageRequest = {
  conversationId: '',
  message: '',
  imageFile: null // File object
}

export const ChatResponse = {
  message: '' // Response from AI
}

/* ====== Helpers ====== */
function normalizeAxiosError(err) {
  const msg =
    err?.response?.data?.message ||
    err?.response?.data?.error ||
    err?.message ||
    "Unknown error";
  return new Error(msg);
}

// Helper to get authenticated headers for fetch requests
function getAuthenticatedHeaders(additionalHeaders = {}) {
  const headers = {
    ...additionalHeaders
  };
  
  const token = getToken();
  if (token) {
    headers['Authorization'] = `Bearer ${token}`;
  }
  
  return headers;
}

// Helper to validate and clean courseId
function validateCourseId(courseId) {
  if (!courseId || typeof courseId !== 'string') {
    throw new Error(`Invalid courseId: ${courseId}`);
  }
  
  // Clean courseId - remove any unwanted characters or functions
  const cleanId = courseId.trim().replace(/[^a-zA-Z0-9\-_]/g, '');
  
  if (!cleanId) {
    throw new Error(`Invalid courseId after cleaning: ${courseId}`);
  }
  
  // Check for common UUID format or basic alphanumeric
  if (!/^[a-zA-Z0-9\-_]{8,}$/.test(cleanId)) {
    console.warn('CourseId format may be invalid:', cleanId);
  }
  
  return cleanId;
}

// Conversation ID management - Generate 36-character UUID
function generateConversationId() {
  const uuid = 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) {
    const r = Math.random() * 16 | 0
    const v = c === 'x' ? r : (r & 0x3 | 0x8)
    return v.toString(16)
  })
  
  // Validate UUID length (should be exactly 36 characters)
  if (uuid.length !== 36) {
    console.error('❌ Generated UUID length is not 36:', uuid.length, uuid)
    throw new Error(`Invalid UUID length: ${uuid.length}, expected 36`)
  }
  
  console.log('✅ Generated valid 36-character UUID:', uuid)
  return uuid
}

function getConversationStorageKey(courseId) {
  return `ai_conversation_${courseId}`;
}

function getOrCreateConversationId(courseId) {
  if (!courseId) {
    // Fallback cho trường hợp không có courseId
    const fallbackKey = 'ai_conversation_default';
    let conversationId = localStorage.getItem(fallbackKey);
    
    // Validate existing conversation ID length
    if (conversationId && conversationId.length !== 36) {
      console.warn(`⚠️ Existing conversation ID has invalid length (${conversationId.length}), regenerating...`)
      conversationId = null
    }
    
    if (!conversationId) {
      conversationId = generateConversationId();
      localStorage.setItem(fallbackKey, conversationId);
      console.log(`🆔 Generated new conversation ID (${conversationId.length} chars):`, conversationId);
    } else {
      console.log(`🆔 Using existing conversation ID (${conversationId.length} chars):`, conversationId);
    }
    return conversationId;
  }

  const storageKey = getConversationStorageKey(courseId);
  let conversationId = localStorage.getItem(storageKey);
  
  // Validate existing conversation ID length
  if (conversationId && conversationId.length !== 36) {
    console.warn(`⚠️ Existing conversation ID for course ${courseId} has invalid length (${conversationId.length}), regenerating...`)
    conversationId = null
  }
  
  if (!conversationId) {
    conversationId = generateConversationId();
    localStorage.setItem(storageKey, conversationId);
    console.log(`🆔 Created new conversation ID for course ${courseId} (${conversationId.length} chars):`, conversationId);
  } else {
    console.log(`🆔 Using existing conversation ID for course ${courseId} (${conversationId.length} chars):`, conversationId);
  }
  
  return conversationId;
}

function clearConversationId(courseId) {
  const storageKey = getConversationStorageKey(courseId);
  localStorage.removeItem(storageKey);
  console.log(`Cleared conversation ID for course ${courseId}`);
}

function getAllConversationIds() {
  const conversations = {};
  for (let i = 0; i < localStorage.length; i++) {
    const key = localStorage.key(i);
    if (key && key.startsWith('ai_conversation_')) {
      const courseId = key.replace('ai_conversation_', '');
      conversations[courseId] = localStorage.getItem(key);
    }
  }
  return conversations;
}

/* ====== SSE Chat APIs ====== */

// 1) Chat với JSON response (thay thế SSE streaming)
export async function chatWithAI(chatRequest) {
  try {
    const apiUrl = `${CONFIG.COURSE_API_GATEWAY}/ai-assistant/chat`;
    console.log('AI Assistant API URL:', apiUrl);
    console.log('Chat request:', chatRequest);
    
    const response = await fetch(apiUrl, {
      method: 'POST',
      headers: getAuthenticatedHeaders({
        'Content-Type': 'application/json',
        'Accept': 'application/json'
      }),
      body: JSON.stringify(chatRequest)
    });

    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    const data = await response.json();
    console.log('Chat response:', data);
    
    if (data.code === 0 && data.result) {
      // Handle ChatResponse structure: { message: "..." }
      return data.result.message || '';
    } else {
      throw new Error(data.message || 'Unknown error from server');
    }
    
  } catch (error) {
    console.error("Error in chat:", error);
    throw normalizeAxiosError(error);
  }
}

// 2) Chat với ảnh và JSON response (thay thế SSE streaming)
export async function chatWithAIWithImage(payload) {
  try {
    const form = new FormData();
    if (payload.conversationId) {
      form.append("conversationId", payload.conversationId);
    }
    if (payload.context) {
      form.append("context", payload.context);
    }
    form.append("message", payload.message);
    form.append("image", payload.imageFile); // Field name phải khớp với @ModelAttribute

    console.log('🔄 Sending chat with image request:', {
      conversationId: payload.conversationId,
      message: payload.message,
      hasImage: !!payload.imageFile,
      imageName: payload.imageFile?.name
    });

    const response = await fetch(`${CONFIG.COURSE_API_GATEWAY}/ai-assistant/chat-with-image`, {
      method: 'POST',
      headers: getAuthenticatedHeaders({
        'Accept': 'application/json'
      }),
      body: form
    });

    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    const data = await response.json();
    console.log('✅ Chat with image response:', data);
    
    if (data.code === 0 && data.result) {
      // Handle ChatResponse structure: { message: "..." }
      return data.result.message || '';
    } else {
      throw new Error(data.message || 'Unknown error from server');
    }
    
  } catch (error) {
    console.error("❌ Error chatting with AI with image:", error);
    throw normalizeAxiosError(error);
  }
}

/* ====== Legacy APIs (đã được thay thế) ====== */
// Các API cũ đã được thay thế bằng các API mới ở trên

/* ====== Course-aware Conversation APIs ====== */

// 1) Chat với JSON response và tự động quản lý conversationId theo courseId
export async function chatWithAIForCourse(courseId, message, context) {
  try {
    console.log('🔄 chatWithAIForCourse called with:', { courseId, message, context });
    
    // Validate and clean courseId
    const cleanCourseId = validateCourseId(courseId);
    console.log('📋 Original courseId:', courseId);
    console.log('🧹 Clean courseId:', cleanCourseId);
    
    const conversationId = getOrCreateConversationId(cleanCourseId);
    console.log('💬 Using conversation ID:', conversationId);
    
    const chatRequest = {
      conversationId,
      context: context || 'Course Learning Context',
      message: message
    };
    
    console.log('📤 Chat request:', chatRequest);

    const response = await chatWithAI(chatRequest);
    console.log('✅ Chat response received:', response);
    
    return response;
  } catch (error) {
    console.error("💥 Error in course chat:", error);
    throw error;
  }
}

// 2) Chat với ảnh và JSON response, tự động quản lý conversationId theo courseId
export async function chatWithAIImageForCourse(courseId, message, imageFile) {
  try {
    const conversationId = getOrCreateConversationId(courseId);
    
    const payload = {
      conversationId,
      message,
      imageFile
    };

    const response = await chatWithAIWithImage(payload);
    return response;
  } catch (error) {
    console.error("Error in course image chat:", error);
    throw error;
  }
}

// 3) Reset conversation cho một khóa học cụ thể
export function resetCourseConversation(courseId) {
  clearConversationId(courseId);
  return generateConversationId();
}

// 4) Lấy conversationId hiện tại của khóa học
export function getCourseConversationId(courseId) {
  return getOrCreateConversationId(courseId);
}

// 5) Export conversation management utilities
export const ConversationManager = {
  getOrCreate: getOrCreateConversationId,
  clear: clearConversationId,
  getAll: getAllConversationIds,
  generate: generateConversationId
};
