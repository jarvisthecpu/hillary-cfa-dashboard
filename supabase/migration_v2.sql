-- Migration V2: Module-level tracking, user settings, daily hours
-- Run this against your Supabase project

-- Subtopic tasks (Mark Meldrum video + Q-bank checkboxes per module)
CREATE TABLE IF NOT EXISTS subtopic_tasks (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    module_name TEXT NOT NULL,
    task_type TEXT NOT NULL CHECK (task_type IN ('meldrum_video', 'qbank')),
    checked BOOLEAN NOT NULL DEFAULT FALSE,
    updated_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE(user_id, module_name, task_type)
);

-- Subtopic confidence (1-5 scale per module)
CREATE TABLE IF NOT EXISTS subtopic_confidence (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    module_name TEXT NOT NULL,
    confidence_level INTEGER NOT NULL DEFAULT 1 CHECK (confidence_level >= 1 AND confidence_level <= 5),
    updated_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE(user_id, module_name)
);

-- User settings (exam date, total hours goal)
CREATE TABLE IF NOT EXISTS user_settings (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    exam_date DATE NOT NULL DEFAULT '2026-05-19',
    total_hours_goal INTEGER NOT NULL DEFAULT 300,
    updated_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE(user_id)
);

-- Daily hours log (reuses study_sessions concept but dedicated table)
-- We'll keep using study_sessions table which already has user_id, date, hours, subject

-- Enable RLS on new tables
ALTER TABLE subtopic_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE subtopic_confidence ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_settings ENABLE ROW LEVEL SECURITY;

-- RLS policies: users can only access their own data
CREATE POLICY "Users manage own subtopic_tasks" ON subtopic_tasks
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users manage own subtopic_confidence" ON subtopic_confidence
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users manage own user_settings" ON user_settings
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
