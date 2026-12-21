/**
 * Don't Be Lazy Baby - Supabase Client (Backend)
 * Uses service role key for full database access.
 *
 * NOTE: All column names match supabase/migrations/001_initial_schema.sql
 * exactly. Keep this file in sync with the schema.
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
 * (users columns per 001: telegram_id, name, updated_at)
 */
async function upsertTelegramUser(telegramUser) {
    const displayName = `${telegramUser.first_name} ${telegramUser.last_name || ''}`.trim();
    const { data, error } = await supabaseAdmin
        .from('users')
        .upsert({
            telegram_id: telegramUser.id,
            name: displayName || null,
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
 * Get published (unlocked) lessons
 * (lessons has no status/deleted_at/order_index — is_unlocked is the publish flag)
 */
async function getPublishedLessons(limit = 10, offset = 0) {
    const { data, error } = await supabaseAdmin
        .from('lessons')
        .select('id, hsk_level, lesson_number, title, pinyin, is_unlocked')
        .eq('is_unlocked', true)
        .order('hsk_level', { ascending: true })
        .order('lesson_number', { ascending: true })
        .range(offset, offset + limit - 1);

    if (error) throw error;
    return data;
}

/**
 * Get user's homework
 * (homework columns per 001: user_id, is_completed, created_at)
 */
async function getUserHomework(userId, isCompleted = null) {
    let query = supabaseAdmin
        .from('homework')
        .select(`
            *,
            lessons (title)
        `)
        .eq('user_id', userId)
        .order('created_at', { ascending: true });

    if (isCompleted !== null) {
        query = query.eq('is_completed', isCompleted);
    }

    const { data, error } = await query;
    if (error) throw error;
    return data;
}

/**
 * Log an AI interaction
 * (interactions columns per 001: user_id, type, content, sentiment, tone)
 */
async function logInteraction({ userId, type, content, sentiment = 'neutral', tone = 'casual' }) {
    const { data, error } = await supabaseAdmin
        .from('interactions')
        .insert({
            user_id: userId,
            type,
            content,
            sentiment,
            tone,
        })
        .select()
        .single();

    if (error) throw error;
    return data;
}

/**
 * Get pending reminders to send
 * (reminders columns per 001: remind_at, is_sent; users join via telegram_id, name)
 */
async function getPendingReminders() {
    const { data, error } = await supabaseAdmin
        .from('reminders')
        .select(`
            *,
            users (telegram_id, name)
        `)
        .eq('is_sent', false)
        .lte('remind_at', new Date().toISOString())
        .order('remind_at', { ascending: true });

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
