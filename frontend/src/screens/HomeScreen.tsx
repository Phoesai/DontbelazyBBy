import React from 'react';
import { View, Text, StyleSheet, TouchableOpacity, Image } from 'react-native';
import { THEME } from '../utils/theme';
import { TRANSLATIONS } from '../utils/i18n';

const HomeScreen = () => {
  const theme = THEME.pink; // Default theme
  const lang = 'my'; // Default language

  return (
    <View style={[styles.container, { backgroundColor: theme.background }]}>
      {/* Header with Streak */}
      <View style={styles.header}>
        <Text style={[styles.streakText, { color: theme.primary }]}>
          🔥 7 Days Streak!
        </Text>
      </View>

      {/* CoCo Avatar Section */}
      <View style={styles.cocoSection}>
        <View style={[styles.avatarCircle, { borderColor: theme.primary }]}>
           <Text style={{ fontSize: 40 }}>👦</Text>
        </View>
        <Text style={[styles.cocoName, { color: theme.accent }]}>CoCo (ကိုကို)</Text>
        <Text style={[styles.bubble, { backgroundColor: theme.secondary }]}>
          "{TRANSLATIONS[lang].dont_be_lazy}"
        </Text>
      </View>

      {/* Action Buttons */}
      <TouchableOpacity style={[styles.button, { backgroundColor: theme.primary }]}>
        <Text style={styles.buttonText}>{TRANSLATIONS[lang].start_lesson}</Text>
      </TouchableOpacity>

      <TouchableOpacity style={[styles.button, { backgroundColor: theme.accent, marginTop: 15 }]}>
        <Text style={styles.buttonText}>{TRANSLATIONS[lang].homework}</Text>
      </TouchableOpacity>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    alignItems: 'center',
    padding: 20,
  },
  header: {
    width: '100%',
    alignItems: 'flex-end',
    marginTop: 40,
  },
  streakText: {
    fontSize: 18,
    fontWeight: 'bold',
  },
  cocoSection: {
    alignItems: 'center',
    marginTop: 50,
    marginBottom: 50,
  },
  avatarCircle: {
    width: 120,
    height: 120,
    borderRadius: 60,
    borderWidth: 4,
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: 'white',
  },
  cocoName: {
    fontSize: 24,
    fontWeight: 'bold',
    marginTop: 10,
  },
  bubble: {
    padding: 15,
    borderRadius: 20,
    marginTop: 15,
    maxWidth: '80%',
  },
  button: {
    width: '80%',
    padding: 15,
    borderRadius: 25,
    alignItems: 'center',
  },
  buttonText: {
    color: 'white',
    fontSize: 18,
    fontWeight: 'bold',
  },
});

export default HomeScreen;
