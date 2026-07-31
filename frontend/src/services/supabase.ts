/**
 * Don't Be Lazy Baby - Supabase Client
 * Frontend service for Supabase connection
 */

import { createClient } from '@supabase/supabase-js';
import AsyncStorage from '@react-native-async-storage/async-storage';

const SUPABASE_URL = process.env.EXPO_PUBLIC_SUPABASE_URL!;
const SUPABASE_ANON_KEY = process.env.EXPO_PUBLIC_SUPABASE_ANON_KEY!;

if (!SUPABASE_URL || SUPABASE_URL.includes('your-project-id')) {
    console.warn('⚠️ EXPO_PUBLIC_SUPABASE_URL is not configured in .env');
}

if (!SUPABASE_ANON_KEY || SUPABASE_ANON_KEY.includes('your-supabase')) {
    console.warn('⚠️ EXPO_PUBLIC_SUPABASE_ANON_KEY is not configured in .env');
}

export const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY, {
    auth: {
        storage: AsyncStorage,
        autoRefreshToken: true,
        persistSession: true,
        detectSessionInUrl: false,
    },
});

export default supabase;
