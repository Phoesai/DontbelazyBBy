/**
 * Don't Be Lazy Baby - Theme Constants
 */

export const THEME = {
    pink: {
        primary: '#FF69B4',
        secondary: '#FFB6D9',
        background: '#FFF0F5',
        accent: '#FF1493',
        text: '#4A4A4A',
        white: '#FFFFFF',
    },
    dark: {
        primary: '#FF1493',
        secondary: '#4A4A4A',
        background: '#1A1A1A',
        accent: '#FF69B4',
        text: '#FFFFFF',
        white: '#2A2A2A',
    }
};

export type ThemeType = typeof THEME.pink;
