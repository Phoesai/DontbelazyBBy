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

/**
 * CoCo persona response contract (see README):
 * { message, tone, suggested_action, greeting }
 */
export interface CoCoResponse {
    message: string;
    tone: 'casual' | 'strict';
    suggested_action: 'next_lesson' | 'review' | 'homework' | 'practice';
    greeting: string;
}

export interface HomeworkFeedback {
    score: number;
    feedback: string;
}

/**
 * Send a message to the AI tutor
 * POST /api/v1/chat → CoCoResponse
 */
export const sendAIMessage = async (
    messages: ChatMessage[],
    userId: string
): Promise<CoCoResponse> => {
    const response = await apiClient.post('/chat', {
        messages,
        user_id: userId,
    });
    return response.data;
};

/**
 * Get AI feedback on homework submission
 * POST /api/v1/homework/submit → HomeworkFeedback
 */
export const getHomeworkFeedback = async (
    homeworkId: string,
    userAnswer: string
): Promise<HomeworkFeedback> => {
    const response = await apiClient.post('/homework/submit', {
        homework_id: homeworkId,
        user_answer: userAnswer,
    });
    return response.data;
};

export default apiClient;
