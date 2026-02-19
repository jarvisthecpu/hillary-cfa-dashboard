-- Hillary's CFA Dashboard - Supabase Migration
-- Run this against the Supabase SQL editor or via REST API

-- Enable RLS on all tables
-- We'll use user_id from auth for multi-user support

CREATE TABLE IF NOT EXISTS study_goals (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    date DATE NOT NULL DEFAULT CURRENT_DATE,
    goal_id TEXT NOT NULL,
    checked BOOLEAN NOT NULL DEFAULT false,
    UNIQUE(user_id, date, goal_id)
);

CREATE TABLE IF NOT EXISTS topic_progress (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    topic_name TEXT NOT NULL,
    percentage INTEGER NOT NULL DEFAULT 0 CHECK (percentage >= 0 AND percentage <= 100),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, topic_name)
);

CREATE TABLE IF NOT EXISTS study_sessions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    date DATE NOT NULL DEFAULT CURRENT_DATE,
    hours NUMERIC(4,1) NOT NULL DEFAULT 0,
    subject TEXT
);

CREATE TABLE IF NOT EXISTS practice_questions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    date DATE NOT NULL DEFAULT CURRENT_DATE,
    attempted INTEGER NOT NULL DEFAULT 0,
    correct INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS mock_exams (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    date DATE NOT NULL DEFAULT CURRENT_DATE,
    score NUMERIC(5,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS study_streak (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL UNIQUE,
    current_streak INTEGER NOT NULL DEFAULT 0,
    last_study_date DATE
);

CREATE TABLE IF NOT EXISTS achievements (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
    badge_id TEXT NOT NULL,
    unlocked BOOLEAN NOT NULL DEFAULT false,
    unlocked_at TIMESTAMPTZ,
    UNIQUE(user_id, badge_id)
);

-- Enable Row Level Security
ALTER TABLE study_goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE topic_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE study_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE practice_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE mock_exams ENABLE ROW LEVEL SECURITY;
ALTER TABLE study_streak ENABLE ROW LEVEL SECURITY;
ALTER TABLE achievements ENABLE ROW LEVEL SECURITY;

-- RLS Policies: users can only access their own data
CREATE POLICY "Users access own data" ON study_goals FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users access own data" ON topic_progress FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users access own data" ON study_sessions FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users access own data" ON practice_questions FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users access own data" ON mock_exams FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users access own data" ON study_streak FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users access own data" ON achievements FOR ALL USING (auth.uid() = user_id);
