-- ============================================================
-- Don't Be Lazy Baby - Supabase Database Migration
-- Migration: 002_additional_features.sql
-- Description: Additional tables for courses, achievements, and notifications
-- ============================================================

-- ============================================================
-- ENUMS required by this migration (not defined in 001)
-- ============================================================

CREATE TYPE lesson_difficulty AS ENUM ('beginner', 'intermediate', 'advanced');
CREATE TYPE lesson_status AS ENUM ('draft', 'published', 'archived');
CREATE TYPE ai_model AS ENUM ('gemini-flash', 'gemini-pro', 'gpt-4o', 'claude-3-haiku');

-- ============================================================
-- TABLE: courses (groups lessons into structured courses)
-- ============================================================

CREATE TABLE IF NOT EXISTS courses (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    creator_id      UUID REFERENCES users(id) ON DELETE SET NULL,
    title           VARCHAR(255) NOT NULL,
    description     TEXT,
    thumbnail_url   TEXT,
    difficulty      lesson_difficulty DEFAULT 'beginner',
    status          lesson_status DEFAULT 'draft',
    language        VARCHAR(10) DEFAULT 'en',
    tags            TEXT[] DEFAULT '{}',
    total_xp        INTEGER DEFAULT 0,
    estimated_hours DECIMAL(5,1) DEFAULT 0,
    order_index     INTEGER DEFAULT 0,
    metadata        JSONB DEFAULT '{}',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at      TIMESTAMPTZ
);

-- Junction table: course_lessons
CREATE TABLE IF NOT EXISTS course_lessons (
    course_id       UUID NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
    lesson_id       UUID NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    order_index     INTEGER DEFAULT 0,
    PRIMARY KEY (course_id, lesson_id)
);

-- ============================================================
-- TABLE: achievements (badges and milestones)
-- ============================================================

CREATE TABLE IF NOT EXISTS achievements (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name            VARCHAR(100) NOT NULL UNIQUE,
    description     TEXT,
    icon_url        TEXT,
    xp_reward       INTEGER DEFAULT 0,
    condition_type  VARCHAR(50),                          -- e.g. 'streak_days', 'lessons_completed', 'xp_total'
    condition_value INTEGER,                              -- Threshold value to unlock
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- TABLE: user_achievements (earned achievements)
CREATE TABLE IF NOT EXISTS user_achievements (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    achievement_id  UUID NOT NULL REFERENCES achievements(id) ON DELETE CASCADE,
    earned_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, achievement_id)
);

-- ============================================================
-- TABLE: ai_conversations (persistent chat history)
-- ============================================================

CREATE TABLE IF NOT EXISTS ai_conversations (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    lesson_id       UUID REFERENCES lessons(id) ON DELETE SET NULL,
    title           VARCHAR(255),
    messages        JSONB NOT NULL DEFAULT '[]',          -- Array of {role, content, timestamp}
    ai_model        ai_model DEFAULT 'gemini-flash',
    total_tokens    INTEGER DEFAULT 0,
    is_archived     BOOLEAN DEFAULT FALSE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_ai_conversations_user_id ON ai_conversations(user_id);
CREATE INDEX idx_ai_conversations_created_at ON ai_conversations(created_at DESC);

-- ============================================================
-- RLS for new tables
-- ============================================================

ALTER TABLE courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE course_lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE achievements ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_achievements ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_conversations ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view published courses"
    ON courses FOR SELECT
    USING (status = 'published' AND deleted_at IS NULL);

CREATE POLICY "Anyone can view achievements"
    ON achievements FOR SELECT TO authenticated
    USING (true);

CREATE POLICY "Users can view own achievements"
    ON user_achievements FOR SELECT
    USING (auth.uid() = (SELECT auth_id FROM users WHERE id = user_id));

CREATE POLICY "Users can manage own conversations"
    ON ai_conversations FOR ALL
    USING (auth.uid() = (SELECT auth_id FROM users WHERE id = user_id));

-- ============================================================
-- SEED: Default achievements
-- ============================================================

INSERT INTO achievements (name, description, xp_reward, condition_type, condition_value) VALUES
('First Step', 'Complete your very first lesson!', 10, 'lessons_completed', 1),
('On Fire!', 'Maintain a 3-day study streak.', 20, 'streak_days', 3),
('Week Warrior', 'Maintain a 7-day study streak.', 50, 'streak_days', 7),
('Month Master', 'Maintain a 30-day study streak.', 200, 'streak_days', 30),
('XP Hunter', 'Earn 100 total XP.', 15, 'xp_total', 100),
('XP Champion', 'Earn 1000 total XP.', 100, 'xp_total', 1000),
('Homework Hero', 'Submit 5 homework assignments.', 30, 'homework_submitted', 5),
('Chatterbox', 'Have 10 AI conversations.', 25, 'ai_conversations', 10)
ON CONFLICT (name) DO NOTHING;

-- ============================================================
-- TRIGGER FUNCTION: sets updated_at on every UPDATE
-- ============================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================================
-- TRIGGER: update_updated_at for new tables
-- ============================================================

CREATE TRIGGER trigger_courses_updated_at
    BEFORE UPDATE ON courses
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_ai_conversations_updated_at
    BEFORE UPDATE ON ai_conversations
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
