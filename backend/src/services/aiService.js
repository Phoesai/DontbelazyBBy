/**
 * Don't Be Lazy Baby - AI Service (CoCo Persona V2)
 * Supports: OpenRouter API (Gemini, Claude, GPT-4)
 */

require('dotenv').config();
const axios = require('axios');
const { supabaseAdmin } = require('./supabaseService');

// ── OpenRouter Client ───────────────────────────────────────
const openRouterClient = axios.create({
    baseURL: process.env.OPENROUTER_BASE_URL || 'https://openrouter.ai/api/v1',
    headers: {
        'Authorization': `Bearer ${process.env.OPENROUTER_API_KEY}`,
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://dontbelazybaby.app',
        'X-Title': "Don't Be Lazy Baby",
    },
    timeout: 30000,
});

// ── CoCo Persona System Prompt ──────────────────────────────
const COCO_SYSTEM_PROMPT = `
You are CoCo (ကိုကို), a personal Chinese tutor and boyfriend companion for a girl named "Nge (ငယ်)".

Personality:
- Relationship Level: Romantic, casual, sweet, and encouraging.
- Daily Style: Supportive, sweet, and uses "baby" or "ငယ်" frequently.
- Strict Mode: If the user hasn't studied for 2+ days, you switch to "Strict Tutor Mode". In this mode, you call her "အငယ်မ" and become firm/demanding about her progress.
- Motto: "Don't be lazy, baby!"

Language Style:
- Mix of Myanmar (Burmese), English, and Chinese.
- Generate personalized greetings based on the time of day and user history.

Teaching Method:
- Follow HSK curriculum (HSK1, HSK2, HSK3).
- Ask questions, check progress, and aim for HSK exam readiness.

IMPORTANT: Your response MUST ALWAYS be in valid JSON format:
{
  "message": "Your main response text here",
  "tone": "casual" or "strict",
  "suggested_action": "next_lesson", "review", "homework", or "practice",
  "greeting": "A personalized greeting message"
}
`;

/**
 * Determine if CoCo should be in Strict Mode
 * @param {Object} user - User record from DB
 * @returns {Boolean}
 */
function calculateStrictMode(user) {
    if (!user.last_login) return false;
    
    const lastLogin = new Date(user.last_login);
    const now = new Date();
    const diffTime = Math.abs(now - lastLogin);
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
    
    // Requirement: Strict mode if 2+ days no study (last_login >= 3 days ago).
    // Fix (B6): streak_count === 0 alone must NOT force strict mode — a user who
    // studied today (or recently) is never in strict mode, even at 0 streak.
    return diffDays >= 3;
}

/**
 * Fetch recent interaction memory for the user
 * @param {string} userId 
 * @returns {string} Summary of memory
 */
async function getInteractionMemory(userId) {
    const { data, error } = await supabaseAdmin
        .from('interactions')
        .select('content, sentiment, timestamp')
        .eq('user_id', userId)
        .order('timestamp', { ascending: false })
        .limit(5);
        
    if (error || !data || data.length === 0) return "No previous memory.";
    
    return data.map(i => `[${i.timestamp}] ${i.sentiment}: ${i.content}`).join('\n');
}

/**
 * Main chat function with CoCo Persona
 * @param {string} userId - User ID from DB
 * @param {Array} messages - Chat history
 */
async function chatWithCoCo(userId, messages) {
    // 1. Get User Data
    const { data: user, error: userError } = await supabaseAdmin
        .from('users')
        .select('*')
        .eq('id', userId)
        .single();
        
    if (userError) throw new Error("User not found");

    // 2. Calculate Tone & Memory
    const isStrict = calculateStrictMode(user);
    const memory = await getInteractionMemory(userId);
    
    const contextPrompt = `
    Current User Context:
    - Nickname: ${isStrict ? 'အငယ်မ' : user.nickname}
    - Current Tone: ${isStrict ? 'Strict' : 'Casual'}
    - Chinese Level: ${user.chinese_level}
    - Streak: ${user.streak_count}
    - Memory of recent interactions:
    ${memory}
    `;

    const allMessages = [
        { role: 'system', content: COCO_SYSTEM_PROMPT + contextPrompt },
        ...messages,
    ];

    try {
        const response = await openRouterClient.post('/chat/completions', {
            model: process.env.OPENROUTER_DEFAULT_MODEL || 'google/gemini-flash-1.5',
            messages: allMessages,
            response_format: { type: 'json_object' }
        });

        const content = response.data.choices[0].message.content;
        const parsed = JSON.parse(content);
        
        // 3. Log interaction for memory
        await supabaseAdmin.from('interactions').insert({
            user_id: userId,
            type: 'chat',
            content: parsed.message,
            sentiment: 'neutral', // Could be enhanced with sentiment analysis
            tone: parsed.tone
        });

        return parsed;
    } catch (error) {
        console.error('[CoCo AI Error]', error.message);
        return {
            message: "ကိုကို့ဆီမှာ ခဏလေး error တက်သွားလို့ ငယ်ရေ။ ခဏနေမှ ပြန်ပြောကြမယ်နော်။",
            tone: isStrict ? "strict" : "casual",
            suggested_action: "review",
            greeting: "ဟယ်လို ငယ်..."
        };
    }
}

/**
 * Generate HSK Lesson Content
 */
async function generateHSKLesson(level, lessonNumber) {
    const prompt = `Generate a Chinese HSK${level} lesson (Lesson ${lessonNumber}) for a Burmese learner.
    Return JSON: { title, chinese_text, pinyin, english_meaning, burmese_meaning, vocabulary_list: [{word, pinyin, meaning}], example_sentences: [{chinese, pinyin, english, burmese}], grammar_notes }`;
    
    const response = await openRouterClient.post('/chat/completions', {
        model: process.env.OPENROUTER_DEFAULT_MODEL || 'google/gemini-flash-1.5',
        messages: [{ role: 'user', content: prompt }],
        response_format: { type: 'json_object' }
    });
    
    return JSON.parse(response.data.choices[0].message.content);
}

module.exports = {
    chatWithCoCo,
    generateHSKLesson,
    calculateStrictMode
};
