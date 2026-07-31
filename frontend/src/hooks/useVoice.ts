/**
 * Don't Be Lazy Baby - Voice Hook
 * Web Speech API integration for voice input/output
 * Works on Expo Web; for native, uses expo-speech and expo-av
 */

import { useState, useCallback, useRef } from 'react';
import * as Speech from 'expo-speech';
import { Platform } from 'react-native';

interface VoiceState {
    isListening: boolean;
    isSpeaking: boolean;
    transcript: string;
    error: string | null;
}

interface UseVoiceReturn extends VoiceState {
    startListening: () => void;
    stopListening: () => void;
    speak: (text: string, options?: SpeakOptions) => void;
    stopSpeaking: () => void;
    clearTranscript: () => void;
}

interface SpeakOptions {
    language?: string;
    pitch?: number;
    rate?: number;
}

export function useVoice(): UseVoiceReturn {
    const [state, setState] = useState<VoiceState>({
        isListening: false,
        isSpeaking: false,
        transcript: '',
        error: null,
    });

    // Web Speech API recognition ref
    const recognitionRef = useRef<any>(null);

    // ── Text-to-Speech ──────────────────────────────────────
    const speak = useCallback((text: string, options: SpeakOptions = {}) => {
        setState(prev => ({ ...prev, isSpeaking: true, error: null }));

        Speech.speak(text, {
            language: options.language || 'en-US',
            pitch: options.pitch || 1.0,
            rate: options.rate || 0.9,
            onStart: () => setState(prev => ({ ...prev, isSpeaking: true })),
            onDone: () => setState(prev => ({ ...prev, isSpeaking: false })),
            onError: (error) => setState(prev => ({
                ...prev,
                isSpeaking: false,
                error: error.message,
            })),
        });
    }, []);

    const stopSpeaking = useCallback(() => {
        Speech.stop();
        setState(prev => ({ ...prev, isSpeaking: false }));
    }, []);

    // ── Speech-to-Text ──────────────────────────────────────
    const startListening = useCallback(() => {
        setState(prev => ({ ...prev, error: null, transcript: '' }));

        if (Platform.OS === 'web') {
            // Web Speech API (browser)
            const SpeechRecognition =
                (window as any).SpeechRecognition ||
                (window as any).webkitSpeechRecognition;

            if (!SpeechRecognition) {
                setState(prev => ({
                    ...prev,
                    error: 'Speech recognition is not supported in this browser.',
                }));
                return;
            }

            const recognition = new SpeechRecognition();
            recognition.continuous = false;
            recognition.interimResults = true;
            recognition.lang = 'en-US';

            recognition.onstart = () => {
                setState(prev => ({ ...prev, isListening: true }));
            };

            recognition.onresult = (event: any) => {
                let interimTranscript = '';
                let finalTranscript = '';

                for (let i = event.resultIndex; i < event.results.length; i++) {
                    const transcript = event.results[i][0].transcript;
                    if (event.results[i].isFinal) {
                        finalTranscript += transcript;
                    } else {
                        interimTranscript += transcript;
                    }
                }

                setState(prev => ({
                    ...prev,
                    transcript: finalTranscript || interimTranscript,
                }));
            };

            recognition.onerror = (event: any) => {
                setState(prev => ({
                    ...prev,
                    isListening: false,
                    error: `Speech recognition error: ${event.error}`,
                }));
            };

            recognition.onend = () => {
                setState(prev => ({ ...prev, isListening: false }));
            };

            recognitionRef.current = recognition;
            recognition.start();
        } else {
            // Native: expo-av or @react-native-voice/voice
            // TODO: Implement native voice recording with expo-av
            setState(prev => ({
                ...prev,
                error: 'Native voice recording - implement with expo-av',
            }));
        }
    }, []);

    const stopListening = useCallback(() => {
        if (recognitionRef.current) {
            recognitionRef.current.stop();
            recognitionRef.current = null;
        }
        setState(prev => ({ ...prev, isListening: false }));
    }, []);

    const clearTranscript = useCallback(() => {
        setState(prev => ({ ...prev, transcript: '' }));
    }, []);

    return {
        ...state,
        startListening,
        stopListening,
        speak,
        stopSpeaking,
        clearTranscript,
    };
}

export default useVoice;
