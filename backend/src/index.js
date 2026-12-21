/**
 * Don't Be Lazy Baby - CoCo Edition API
 */

require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const { chatWithCoCo, generateHSKLesson } = require('./services/aiService');
const { supabaseAdmin } = require('./services/supabaseService');

const app = express();
const PORT = process.env.PORT || 3001;
const API_PREFIX = process.env.API_PREFIX || '/api/v1';

app.use(helmet());
app.use(cors());
app.use(morgan('dev'));
app.use(express.json());

// ── AI Chat (CoCo) ──────────────────────────────────────────
// Contract (see README): body { messages, user_id } -> CoCo JSON
// { message, tone, suggested_action, greeting }
app.post(`${API_PREFIX}/chat`, async (req, res) => {
    try {
        const { messages, user_id } = req.body;
        const response = await chatWithCoCo(user_id, messages);
        res.json(response);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// ── Lessons ─────────────────────────────────────────────────
app.post(`${API_PREFIX}/lessons/generate`, async (req, res) => {
    try {
        const { level, lessonNumber } = req.body;
        const lessonData = await generateHSKLesson(level, lessonNumber);
        
        // Save to Supabase
        const { data, error } = await supabaseAdmin
            .from('lessons')
            .insert({ ...lessonData, hsk_level: level, lesson_number: lessonNumber })
            .select()
            .single();
            
        if (error) throw error;
        res.json(data);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

app.get(`${API_PREFIX}/lessons/:id`, async (req, res) => {
    const { data, error } = await supabaseAdmin
        .from('lessons')
        .select('*')
        .eq('id', req.params.id)
        .single();
    if (error) return res.status(404).json({ error: 'Lesson not found' });
    res.json(data);
});

// ── Homework ────────────────────────────────────────────────
app.post(`${API_PREFIX}/homework/generate`, async (req, res) => {
    // Logic to generate homework based on lesson content
    res.json({ message: "Homework generation stub" });
});

app.post(`${API_PREFIX}/homework/submit`, async (req, res) => {
    const { homework_id, user_answer } = req.body;
    // AI analysis of answer
    res.json({ score: 85, feedback: "Good job, baby!" });
});

// ── Voice & Writing Analysis (OCR/AI) ───────────────────────
app.post(`${API_PREFIX}/voice/analyze`, async (req, res) => {
    // Analyze pronunciation using AI
    res.json({ accuracy: 0.9, feedback: "Your pinyin is improving!" });
});

app.post(`${API_PREFIX}/writing/analyze`, async (req, res) => {
    // Handwriting analysis (Image-to-Text AI)
    res.json({ recognized_text: "你好", correct: true });
});

// ── Progress & Streaks ──────────────────────────────────────
app.get(`${API_PREFIX}/progress`, async (req, res) => {
    // Fetch user progress
    res.json({ lessons_completed: 5, streak: 3 });
});

app.post(`${API_PREFIX}/streak/check`, async (req, res) => {
    // Check for 7-day streak to trigger Wish Box
    res.json({ streak_count: 7, wish_box_triggered: true });
});

// ── Telegram Reminders ──────────────────────────────────────
app.post(`${API_PREFIX}/reminder/schedule`, async (req, res) => {
    const { user_id, time } = req.body;
    // Update user's daily_study_time in DB
    res.json({ status: 'scheduled', time });
});

app.listen(PORT, () => {
    console.log(`🚀 CoCo API running on http://localhost:${PORT}`);
});
