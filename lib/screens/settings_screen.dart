import 'package:flutter/material.dart';

import '../services/biometric_service.dart';
import '../services/notification_service.dart';
import '../services/preferences_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
    required this.onBiometricSettingChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;
  final ValueChanged<bool> onBiometricSettingChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _biometricEnabled = false;
  bool _biometricSupported = true;
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final bool bioEnabled = await PreferencesService.instance
        .getBiometricEnabled();
    final bool bioSupported = await BiometricService.instance.canAuthenticate();
    final bool remEnabled = await PreferencesService.instance
        .getReminderEnabled();
    final TimeOfDay remTime = await PreferencesService.instance
        .getReminderTime();

    if (!mounted) return;
    setState(() {
      _biometricSupported = bioSupported;
      _biometricEnabled = bioSupported && bioEnabled;
      _reminderEnabled = remEnabled;
      _reminderTime = remTime;
      _isLoading = false;
    });
  }

  Future<void> _toggleBiometric(bool value) async {
    if (!_biometricSupported) return;

    if (value) {
      final AuthResult result = await BiometricService.instance.authenticate(
        biometricOnly: false,
        reason: 'Verifikasi untuk mengaktifkan Kunci Biometrik MyNotes',
      );

      if (!mounted) return;

      if (!result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.message ?? 'Verifikasi gagal. Kunci Biometrik belum aktif.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }

    await PreferencesService.instance.setBiometricEnabled(value);
    widget.onBiometricSettingChanged(value);
    if (!mounted) return;
    setState(() => _biometricEnabled = value);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value
              ? 'Kunci Biometrik diaktifkan'
              : 'Kunci Biometrik dinonaktifkan',
        ),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Future<void> _toggleReminder(bool value) async {
    if (value) {
      final bool scheduled = await NotificationService.instance
          .scheduleDailyReminder(_reminderTime);

      if (!mounted) return;

      if (!scheduled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Izin notifikasi diperlukan untuk mengaktifkan pengingat harian.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    } else {
      await NotificationService.instance.cancelDailyReminder();
    }

    await PreferencesService.instance.setReminderEnabled(value);
    if (!mounted) return;
    setState(() => _reminderEnabled = value);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value
              ? 'Pengingat harian aktif pukul ${DateFormatter.timeOfDay(_reminderTime)}'
              : 'Pengingat harian dinonaktifkan',
        ),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Future<void> _pickReminderTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      helpText: 'Pilih waktu pengingat',
      cancelText: 'Batal',
      confirmText: 'Simpan',
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked == null) return;

    await PreferencesService.instance.setReminderTime(picked);
    if (_reminderEnabled) {
      await NotificationService.instance.scheduleDailyReminder(picked);
    }

    if (!mounted) return;
    setState(() => _reminderTime = picked);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Waktu pengingat diatur ke pukul ${DateFormatter.timeOfDay(picked)}',
        ),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Future<void> _toggleDarkMode(bool value) async {
    await PreferencesService.instance.setDarkMode(value);
    widget.onDarkModeChanged(value);
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        final ThemeData theme = Theme.of(context);
        final bool isDark = theme.brightness == Brightness.dark;
        final Color badgeBg = isDark
            ? AppColors.primaryLightDark
            : AppColors.primaryLight;
        final Color badgeFg = isDark
            ? const Color(0xFFAAD8D3)
            : AppColors.primary;

        return AlertDialog(
          contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.note_alt_rounded, color: badgeFg, size: 32),
              ),
              const SizedBox(height: 14),
              Text(
                'MyNotes',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Versi 1.0.0',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Catatan harian yang simpel. Semua catatan tersimpan secara lokal di perangkat Anda tanpa internet, akun, maupun sinkronisasi cloud.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color secondaryText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final Color sectionColor = isDark
        ? const Color(0xFF9AD0CA)
        : AppColors.primary;

    if (_isLoading) {
      return const SafeArea(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: <Widget>[
          Text(
            'Pengaturan',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.textPrimaryDark : AppColors.primary,
            ),
          ),
          const SizedBox(height: 20),

          // Grup KEAMANAN
          _SectionLabel(label: 'KEAMANAN', color: sectionColor),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              secondary: Icon(
                Icons.fingerprint_rounded,
                color: _biometricSupported ? sectionColor : secondaryText,
              ),
              title: const Text(
                'Kunci Biometrik',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                _biometricSupported
                    ? 'Sidik jari / wajah saat membuka aplikasi'
                    : 'Perangkat ini belum mendukung biometrik atau kunci layar',
                style: TextStyle(color: secondaryText, fontSize: 13),
              ),
              value: _biometricEnabled,
              onChanged: _biometricSupported ? _toggleBiometric : null,
            ),
          ),
          const SizedBox(height: 20),

          // Grup PENGINGAT
          _SectionLabel(label: 'PENGINGAT', color: sectionColor),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  secondary: Icon(
                    Icons.notifications_outlined,
                    color: sectionColor,
                  ),
                  title: const Text(
                    'Pengingat Harian',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Ingatkan saya untuk mencatat',
                    style: TextStyle(color: secondaryText, fontSize: 13),
                  ),
                  value: _reminderEnabled,
                  onChanged: _toggleReminder,
                ),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  leading: Icon(Icons.access_time_rounded, color: sectionColor),
                  title: const Text(
                    'Waktu Pengingat',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Setiap hari pukul ${DateFormatter.timeOfDay(_reminderTime)}',
                    style: TextStyle(color: secondaryText, fontSize: 13),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.primaryLightDark
                          : AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      DateFormatter.timeOfDay(_reminderTime),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: sectionColor,
                      ),
                    ),
                  ),
                  onTap: _pickReminderTime,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Grup TAMPILAN
          _SectionLabel(label: 'TAMPILAN', color: sectionColor),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              secondary: Icon(Icons.dark_mode_outlined, color: sectionColor),
              title: const Text(
                'Mode Gelap',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'Nyaman dipakai di malam hari',
                style: TextStyle(color: secondaryText, fontSize: 13),
              ),
              value: widget.isDarkMode,
              onChanged: _toggleDarkMode,
            ),
          ),
          const SizedBox(height: 20),

          // Grup TENTANG
          _SectionLabel(label: 'TENTANG', color: sectionColor),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              leading: Icon(Icons.info_outline_rounded, color: sectionColor),
              title: const Text(
                'Tentang MyNotes',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'Versi 1.0.0',
                style: TextStyle(color: secondaryText, fontSize: 13),
              ),
              trailing: Icon(Icons.chevron_right_rounded, color: secondaryText),
              onTap: _showAboutDialog,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
          color: color,
        ),
      ),
    );
  }
}
