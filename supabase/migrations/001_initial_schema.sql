-- ============================================================
-- Don't Be Lazy Baby - "CoCo Edition" Initial Schema (V2)
-- Migration: 001_initial_schema.sql
-- Description: Refined Database schema for HSK Chinese learning with CoCo persona
-- ============================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- ENUMS
-- ============================================================

CREATE TYPE hsk_level AS ENUM ('HSK1', 'HSK2', 'HSK3');
CREATE TYPE homework_type AS ENUM ('multiple_choice', 'fill_blank', 'speaking', 'writing');
CREATE TYPE interaction_type AS ENUM ('chat', 'homework', 'lesson');
CREATE TYPE sentiment_type AS ENUM ('positive', 'neutral', 'frustrated');
CREATE TYPE ai_tone AS ENUM ('casual', 'strict');

-- ============================================================
-- TABLE: users
-- ============================================================

CREATE TABLE IF NOT EXISTS users (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    auth_id         UUID UNIQUE,                          -- Supabase Auth UID
    telegram_id     BIGINT UNIQUE,                        -- Telegram User ID
    email           VARCHAR(255) UNIQUE,
    name            VARCHAR(100),                         -- Real name
    nickname        VARCHAR(100) DEFAULT 'Nge (ငယ်)',      -- CoCo will use this
    chinese_level   hsk_level DEFAULT 'HSK1',
    study_goal      TEXT,
    daily_study_time TIME DEFAULT '19:00',
    preferred_greeting TEXT,
    strict_mode     BOOLEAN DEFAULT FALSE,                -- True if 2 days no study
    streak_count    INTEGER DEFAULT 0,
    last_login      TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- TABLE: lessons
-- ============================================================

CREATE TABLE IF NOT EXISTS lessons (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    hsk_level       hsk_level NOT NULL DEFAULT 'HSK1',
    lesson_number   INTEGER NOT NULL,
    title           VARCHAR(255) NOT NULL,
    chinese_text    TEXT,
    english_meaning TEXT,
    burmese_meaning TEXT,
    pinyin          TEXT,
    audio_url       TEXT,                                 -- Generated via TTS
    vocabulary_list JSONB DEFAULT '[]',                   -- [{word, pinyin, meaning}]
    example_sentences JSONB DEFAULT '[]',                 -- [{chinese, pinyin, english, burmese}]
    grammar_notes   TEXT,
    is_unlocked     BOOLEAN DEFAULT FALSE,                -- Requirement: is_unlocked column
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- TABLE: homework
-- ============================================================

CREATE TABLE IF NOT EXISTS homework (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id         UUID REFERENCES users(id) ON DELETE CASCADE, -- Fix: Link homework to user
    lesson_id       UUID REFERENCES lessons(id) ON DELETE CASCADE,
    type            homework_type NOT NULL,
    question_data   JSONB NOT NULL DEFAULT '{}',          -- Varies by type
    correct_answer  TEXT,
    user_answer     TEXT,
    score           INTEGER DEFAULT 0,                    -- 0-100
    feedback        TEXT,                                 -- AI feedback
    is_completed    BOOLEAN DEFAULT FALSE,
    submitted_at    TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- TABLE: progress
-- ============================================================

CREATE TABLE IF NOT EXISTS progress (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id         UUID REFERENCES users(id) ON DELETE CASCADE, -- Requirement: user_id
    lesson_id       UUID REFERENCES lessons(id) ON DELETE CASCADE, -- Requirement: lesson_id
    homework_score  INTEGER DEFAULT 0,                    -- Requirement: homework_score
    time_spent      INTEGER DEFAULT 0,                    -- Minutes
    completed_at    TIMESTAMPTZ,
    UNIQUE(user_id, lesson_id)
);

-- ============================================================
-- TABLE: interactions (Relationship Memory)
-- ============================================================

CREATE TABLE IF NOT EXISTS interactions (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id         UUID REFERENCES users(id) ON DELETE CASCADE,
    type            interaction_type NOT NULL,
    content         TEXT,
    sentiment       sentiment_type DEFAULT 'neutral',     -- Requirement: sentiment
    tone            ai_tone DEFAULT 'casual',
    timestamp       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- TABLE: wish_box (7-Day Streak Rewards)
-- ============================================================

CREATE TABLE IF NOT EXISTS wish_box (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id         UUID REFERENCES users(id) ON DELETE CASCADE,
    wish_text       TEXT,
    is_granted      BOOLEAN DEFAULT FALSE,
    granted_at      TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- TABLE: reminders
-- ============================================================

CREATE TABLE IF NOT EXISTS reminders (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id         UUID REFERENCES users(id) ON DELETE CASCADE,
    title           VARCHAR(255),
    message         TEXT,
    remind_at       TIMESTAMPTZ,
    is_sent         BOOLEAN DEFAULT FALSE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- RLS POLICIES
-- ============================================================

-- Enable RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE homework ENABLE ROW LEVEL SECURITY;
ALTER TABLE progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE interactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE wish_box ENABLE ROW LEVEL SECURITY;
ALTER TABLE reminders ENABLE ROW LEVEL SECURITY;

-- Helper function to check if the current user owns the record
CREATE OR REPLACE FUNCTION auth_user_owns_record(record_user_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN (SELECT auth_id FROM users WHERE id = record_user_id) = auth.uid();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Users: can only read/update their own profile
CREATE POLICY "Users can view own profile" ON users FOR SELECT USING (auth.uid() = auth_id);
CREATE POLICY "Users can update own profile" ON users FOR UPDATE USING (auth.uid() = auth_id);

-- Lessons: published lessons are readable by all authenticated users
CREATE POLICY "Anyone can view lessons" ON lessons FOR SELECT TO authenticated USING (true);

-- Homework: users see only their own homework
CREATE POLICY "Users can manage own homework" ON homework FOR ALL USING (auth_user_owns_record(user_id));

-- Progress: users see only their own progress
CREATE POLICY "Users can manage own progress" ON progress FOR ALL USING (auth_user_owns_record(user_id));

-- Interactions: users see only their own interactions
CREATE POLICY "Users can manage own interactions" ON interactions FOR ALL USING (auth_user_owns_record(user_id));

-- Wish Box: users see only their own wishes
CREATE POLICY "Users can manage own wishes" ON wish_box FOR ALL USING (auth_user_owns_record(user_id));

-- Reminders: users see only their own reminders
CREATE POLICY "Users can manage own reminders" ON reminders FOR ALL USING (auth_user_owns_record(user_id));

-- ============================================================
-- SEED DATA: Sample HSK1 Lesson
-- ============================================================

INSERT INTO lessons (hsk_level, lesson_number, title, chinese_text, pinyin, burmese_meaning, english_meaning, is_unlocked)
VALUES (
    'HSK1',
    1,
    'Greetings: Ni Hao',
    '你好',
    'Nǐ hǎo',
    'နေကောင်းလား',
    'Hello',
    true
) ON CONFLICT DO NOTHING;
