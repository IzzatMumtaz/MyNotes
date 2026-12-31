import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/biometric_lock_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'services/notification_service.dart';
import 'services/preferences_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);
  await PreferencesService.instance.init();
  await NotificationService.instance.init();

  final bool initialDarkMode = await PreferencesService.instance.getDarkMode();
  final bool initialBiometricEnabled = await PreferencesService.instance
      .getBiometricEnabled();

  runApp(
    MyNotesApp(
      initialDarkMode: initialDarkMode,
      initialBiometricEnabled: initialBiometricEnabled,
    ),
  );
}

class MyNotesApp extends StatefulWidget {
  const MyNotesApp({
    super.key,
    required this.initialDarkMode,
    required this.initialBiometricEnabled,
  });

  final bool initialDarkMode;
  final bool initialBiometricEnabled;

  @override
  State<MyNotesApp> createState() => _MyNotesAppState();
}

class _MyNotesAppState extends State<MyNotesApp> with WidgetsBindingObserver {
  late bool _isDarkMode;
  late bool _biometricEnabled;
  late bool _isLocked;
  bool _wasPaused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _isDarkMode = widget.initialDarkMode;
    _biometricEnabled = widget.initialBiometricEnabled;
    _isLocked = _biometricEnabled;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _wasPaused = true;
    } else if (state == AppLifecycleState.resumed && _wasPaused) {
      _wasPaused = false;
      if (_biometricEnabled && !_isLocked) {
        setState(() => _isLocked = true);
      }
    }
  }

  void _onDarkModeChanged(bool value) {
    setState(() => _isDarkMode = value);
  }

  void _onBiometricSettingChanged(bool value) {
    setState(() {
      _biometricEnabled = value;
      if (!value) {
        _isLocked = false;
      }
    });
  }

  void _onUnlocked() {
    setState(() => _isLocked = false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyNotes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('id', 'ID'),
      supportedLocales: const <Locale>[
        Locale('id', 'ID'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: _isLocked
          ? BiometricLockScreen(onUnlocked: _onUnlocked)
          : MainShell(
              isDarkMode: _isDarkMode,
              onDarkModeChanged: _onDarkModeChanged,
              onBiometricSettingChanged: _onBiometricSettingChanged,
            ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
    required this.onBiometricSettingChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;
  final ValueChanged<bool> onBiometricSettingChanged;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<HomeScreenState> _homeKey = GlobalKey<HomeScreenState>();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      HomeScreen(key: _homeKey),
      SettingsScreen(
        isDarkMode: widget.isDarkMode,
        onDarkModeChanged: widget.onDarkModeChanged,
        onBiometricSettingChanged: widget.onBiometricSettingChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              tooltip: 'Catatan Baru',
              onPressed: () => _homeKey.currentState?.openNewNoteEditor(),
              child: const Icon(Icons.add_rounded, size: 28),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() => _selectedIndex = index);
          if (index == 0) {
            _homeKey.currentState?.loadNotes();
          }
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.notes_outlined),
            selectedIcon: Icon(Icons.notes_rounded),
            label: 'Catatan',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
