/**
 * Don't Be Lazy Baby - Trilingual Support (MY/EN/ZH)
 */

export const TRANSLATIONS = {
    my: {
        welcome: "မင်္ဂလာပါ ငယ်",
        dont_be_lazy: "စာမပျင်းနဲ့နော် baby!",
        start_lesson: "သင်ခန်းစာစမယ်",
        homework: "အိမ်စာ",
        streak: "ရက်ဆက်လေ့လာမှု",
    },
    en: {
        welcome: "Welcome, Nge",
        dont_be_lazy: "Don't be lazy, baby!",
        start_lesson: "Start Lesson",
        homework: "Homework",
        streak: "Study Streak",
    },
    zh: {
        welcome: "你好, 小倪",
        dont_be_lazy: "宝贝，别偷懒！",
        start_lesson: "开始上课",
        homework: "作业",
        streak: "学习天数",
    }
};

export type Language = keyof typeof TRANSLATIONS;
