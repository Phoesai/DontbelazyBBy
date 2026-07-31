/**
 * Don't Be Lazy Baby - Supabase Client (Backend)
 * Uses service role key for full database access
 */

require('dotenv').config();
const { createClient } = require('@supabase/supabase-js');

const SUPABASE_URL = process.env.SUPABASE_URL;
const SUPABASE_SERVICE_ROLE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY;
const SUPABASE_ANON_KEY = process.env.SUPABASE_ANON_KEY;

if (!SUPABASE_URL || SUPABASE_URL.includes('your-project-id')) {
    console.warn('⚠️ SUPABASE_URL is not configured in .env');
}

// Service role client - bypasses RLS (use for admin operations only)
const supabaseAdmin = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: {
        autoRefreshToken: false,
        persistSession: false,
    },
});

// Anon client - respects RLS (use for user-scoped operations)
const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

/**
 * Get user by Telegram ID
 */
async function getUserByTelegramId(telegramId) {
    const { data, error } = await supabaseAdmin
        .from('users')
        .select('*')
        .eq('telegram_id', telegramId)
        .single();

    if (error && error.code !== 'PGRST116') throw error;
    return data;
}

/**
 * Create or update user from Telegram
 */
async function upsertTelegramUser(telegramUser) {
    const { data, error } = await supabaseAdmin
        .from('users')
        .upsert({
            telegram_id: telegramUser.id,
            username: telegramUser.username,
            display_name: `${telegramUser.first_name} ${telegramUser.last_name || ''}`.trim(),
            updated_at: new Date().toISOString(),
        }, {
            onConflict: 'telegram_id',
            returning: 'representation',
        })
        .select()
        .single();

    if (error) throw error;
    return data;
}

/**
 * Get published lessons
 */
async function getPublishedLessons(limit = 10, offset = 0) {
    const { data, error } = await supabaseAdmin
        .from('lessons')
        .select('id, title, description, lesson_type, difficulty, xp_reward, estimated_duration_minutes')
        .eq('status', 'published')
        .is('deleted_at', null)
        .order('order_index', { ascending: true })
        .range(offset, offset + limit - 1);

    if (error) throw error;
    return data;
}

/**
 * Get user's homework
 */
async function getUserHomework(userId, status = null) {
    let query = supabaseAdmin
        .from('homework')
        .select(`
            *,
            lessons (title, description)
        `)
        .eq('assigned_to', userId)
        .is('deleted_at', null)
        .order('due_date', { ascending: true });

    if (status) {
        query = query.eq('status', status);
    }

    const { data, error } = await query;
    if (error) throw error;
    return data;
}

/**
 * Log an AI interaction
 */
async function logInteraction(interaction) {
    const { data, error } = await supabaseAdmin
        .from('interactions')
        .insert({
            user_id: interaction.userId,
            lesson_id: interaction.lessonId || null,
            homework_id: interaction.homeworkId || null,
            session_id: interaction.sessionId,
            interaction_type: interaction.type,
            ai_model: interaction.aiModel || null,
            user_input: interaction.userInput || null,
            ai_response: interaction.aiResponse || null,
            tokens_used: interaction.tokensUsed || 0,
            latency_ms: interaction.latencyMs || null,
            metadata: interaction.metadata || {},
        })
        .select()
        .single();

    if (error) throw error;
    return data;
}

/**
 * Get pending reminders to send
 */
async function getPendingReminders() {
    const { data, error } = await supabaseAdmin
        .from('reminders')
        .select(`
            *,
            users (telegram_id, display_name, telegram_notifications_enabled)
        `)
        .eq('status', 'active')
        .lte('next_send_at', new Date().toISOString())
        .is('deleted_at', null);

    if (error) throw error;
    return data;
}

module.exports = {
    supabase,
    supabaseAdmin,
    getUserByTelegramId,
    upsertTelegramUser,
    getPublishedLessons,
    getUserHomework,
    logInteraction,
    getPendingReminders,
};
