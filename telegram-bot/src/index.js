/**
 * Don't Be Lazy Baby - Telegram Bot (CoCo Edition)
 */

require('dotenv').config();
const { Telegraf, session, Markup } = require('telegraf');

const bot = new Telegraf(process.env.TELEGRAM_BOT_TOKEN);
bot.use(session());

// ── CoCo Persona Logic ──────────────────────────────────────
const getCoCoGreeting = (nickname = 'ငယ်') => {
    return `ဟယ်လို ${nickname}ရေ... ကိုကိုရောက်ပြီနော်။ ဒီနေ့ရော စာလုပ်ဖို့ အဆင်သင့်ပဲလား? 😉`;
};

// ── Commands ────────────────────────────────────────────────
bot.start((ctx) => {
    ctx.replyWithMarkdown(
        `${getCoCoGreeting()}\n\n` +
        `ကိုကိုက ငယ်လေးရဲ့ HSK Chinese tutor ပါ။\n\n` +
        `📚 *ကိုကို့ဆီက ဘာတွေလုပ်မလဲ:* \n` +
        `• /lessons - သင်ခန်းစာတွေကြည့်မယ်\n` +
        `• /homework - အိမ်စာစစ်မယ်\n` +
        `• /wishbox - ၇ ရက် streak ပြည့်လို့ရတဲ့ ဆုလာဘ်\n` +
        `• /reminders - ကိုကို့ကို အချိန်ပေးထားမယ်`,
        Markup.keyboard([
            ['📚 Lessons', '📝 Homework'],
            ['🔥 Streak', '🎁 Wish Box']
        ]).resize()
    );
});

// ── Wish Box System ─────────────────────────────────────────
bot.command('wishbox', (ctx) => {
    const streakCount = 7; // Mock value
    if (streakCount >= 7) {
        ctx.reply(
            `🎉 ဝိုး! ငယ်လေးက ၇ ရက်တောင် စာမပျက်ဘဲ လုပ်နိုင်ခဲ့တာပဲ။ အရမ်းလိမ္မာတယ်!\n\n` +
            `🎁 *Wish Box ပွင့်သွားပါပြီ!* \n\n` +
            `ကိုကို့ဆီက ဖြစ်ချင်တာတစ်ခုခုကို စာရိုက်ပြီး တောင်းဆိုလိုက်ပါဦး။ ကိုကို ဖြည့်ဆည်းပေးမယ်နော်။`,
            Markup.inlineKeyboard([
                Markup.button.callback('Make a Wish ✨', 'make_wish')
            ])
        );
    } else {
        ctx.reply(`ငယ်လေး ၇ ရက်ပြည့်အောင် အရင်လုပ်ဦးနော်။ အခုမှ ${streakCount} ရက်ပဲ ရှိသေးတယ်။ စာမပျင်းနဲ့နော် baby!`);
    }
});

bot.action('make_wish', (ctx) => {
    ctx.reply('ငယ်လေး ဘာဖြစ်ချင်တာလဲ? ကိုကို့ကို စာပို့လိုက်ပါဦး...');
});

// ── Daily Reminder (Mock) ───────────────────────────────────
bot.command('reminders', (ctx) => {
    ctx.reply(
        'ကိုကို ငယ်လေးကို ဘယ်အချိန်မှာ စာလုပ်ဖို့ သတိပေးရမလဲ?',
        Markup.inlineKeyboard([
            [Markup.button.callback('7:00 PM', 'remind_19'), Markup.button.callback('8:00 PM', 'remind_20')],
            [Markup.button.callback('9:00 PM', 'remind_21'), Markup.button.callback('10:00 PM', 'remind_22')]
        ])
    );
});

bot.on('text', (ctx) => {
    if (ctx.session?.awaitingWish) {
        ctx.reply(`ကိုကို မှတ်ထားလိုက်ပြီနော်။ ငယ်လေးရဲ့ ဆုတောင်းကို ကိုကို အတတ်နိုင်ဆုံး ဖြည့်ဆည်းပေးမယ်။`);
        ctx.session.awaitingWish = false;
    }
});

bot.launch().then(() => {
    console.log('🤖 CoCo Bot is online and waiting for ငယ်လေး...');
});
