/**
 * Don't Be Lazy Baby - AI Service (Frontend)
 * Calls the backend API for AI interactions
 * (Never call AI APIs directly from frontend - use backend as proxy)
 */

import axios from 'axios';

const BACKEND_URL = process.env.EXPO_PUBLIC_BACKEND_URL || 'http://localhost:3001';
const API_PREFIX = process.env.EXPO_PUBLIC_API_PREFIX || '/api/v1';

const apiClient = axios.create({
    baseURL: `${BACKEND_URL}${API_PREFIX}`,
    timeout: 30000,
    headers: {
        'Content-Type': 'application/json',
    },
});

// Add auth token to requests
apiClient.interceptors.request.use(async (config) => {
    // TODO: Get token from Supabase session
    // const { data: { session } } = await supabase.auth.getSession();
    // if (session?.access_token) {
    //     config.headers.Authorization = `Bearer ${session.access_token}`;
    // }
    return config;
});

export interface ChatMessage {
    role: 'user' | 'assistant' | 'system';
    content: string;
}

export interface AIResponse {
    message: string;
    model: string;
    tokens_used: number;
}

/**
 * Send a message to the AI tutor
 */
export const sendAIMessage = async (
    messages: ChatMessage[],
    lessonId?: string
): Promise<AIResponse> => {
    const response = await apiClient.post('/ai/chat', {
        messages,
        lesson_id: lessonId,
    });
    return response.data;
};

/**
 * Get AI feedback on homework submission
 */
export const getHomeworkFeedback = async (
    homeworkId: string,
    submission: string
): Promise<AIResponse> => {
    const response = await apiClient.post(`/ai/homework-feedback`, {
        homework_id: homeworkId,
        submission,
    });
    return response.data;
};

export default apiClient;
