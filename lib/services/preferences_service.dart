import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  PreferencesService._internal();

  static final PreferencesService instance = PreferencesService._internal();

  static const String _keyBiometricEnabled = 'biometric_enabled';
  static const String _keyReminderEnabled = 'reminder_enabled';
  static const String _keyReminderHour = 'reminder_hour';
  static const String _keyReminderMinute = 'reminder_minute';
  static const String _keyDarkMode = 'dark_mode';

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Status Kunci Biometrik (default: false)
  Future<bool> getBiometricEnabled() async {
    final prefs = await _instance;
    return prefs.getBool(_keyBiometricEnabled) ?? false;
  }

  Future<void> setBiometricEnabled(bool value) async {
    final prefs = await _instance;
    await prefs.setBool(_keyBiometricEnabled, value);
  }

  // Status Pengingat Harian (default: false)
  Future<bool> getReminderEnabled() async {
    final prefs = await _instance;
    return prefs.getBool(_keyReminderEnabled) ?? false;
  }

  Future<void> setReminderEnabled(bool value) async {
    final prefs = await _instance;
    await prefs.setBool(_keyReminderEnabled, value);
  }

  // Waktu Pengingat Harian (default: 20:00)
  Future<TimeOfDay> getReminderTime() async {
    final prefs = await _instance;
    final int hour = prefs.getInt(_keyReminderHour) ?? 20;
    final int minute = prefs.getInt(_keyReminderMinute) ?? 0;
    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    final prefs = await _instance;
    await prefs.setInt(_keyReminderHour, time.hour);
    await prefs.setInt(_keyReminderMinute, time.minute);
  }

  // Mode Gelap / Dark Mode (default: false)
  Future<bool> getDarkMode() async {
    final prefs = await _instance;
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await _instance;
    await prefs.setBool(_keyDarkMode, value);
  }
}
