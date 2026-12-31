import 'package:flutter/material.dart';

import '../services/biometric_service.dart';
import '../theme/app_theme.dart';

class BiometricLockScreen extends StatefulWidget {
  const BiometricLockScreen({
    super.key,
    required this.onUnlocked,
  });

  final VoidCallback onUnlocked;

  @override
  State<BiometricLockScreen> createState() => _BiometricLockScreenState();
}

class _BiometricLockScreenState extends State<BiometricLockScreen> {
  bool _isAuthenticating = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _authenticate(biometricOnly: true);
    });
  }

  Future<void> _authenticate({required bool biometricOnly}) async {
    if (_isAuthenticating) return;

    setState(() {
      _isAuthenticating = true;
      _statusMessage = null;
    });

    final AuthResult result = await BiometricService.instance.authenticate(
      biometricOnly: biometricOnly,
      reason: biometricOnly
          ? 'Sentuh sensor sidik jari atau pindai wajah untuk membuka MyNotes'
          : 'Gunakan PIN, pola, atau biometrik perangkat untuk membuka MyNotes',
    );

    if (!mounted) return;

    setState(() {
      _isAuthenticating = false;
      if (!result.success) {
        _statusMessage = result.message ?? 'Autentikasi gagal. Silakan coba lagi.';
      }
    });

    if (result.success) {
      widget.onUnlocked();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            children: <Widget>[
              const SizedBox(height: 24),
              // Ikon gembok & identitas aplikasi
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'MyNotes',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Catatan harian yang simpel',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
              const Spacer(),
              // Area sidik jari di tengah
              InkWell(
                onTap: _isAuthenticating
                    ? null
                    : () => _authenticate(biometricOnly: true),
                borderRadius: BorderRadius.circular(64),
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.35),
                      width: 2,
                    ),
                  ),
                  child: _isAuthenticating
                      ? const Center(
                          child: SizedBox(
                            width: 36,
                            height: 36,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          ),
                        )
                      : const Icon(
                          Icons.fingerprint_rounded,
                          color: Colors.white,
                          size: 64,
                        ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Sentuh sensor sidik jari atau pindai wajah untuk membuka catatan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Data biometrik dikelola oleh sistem perangkat',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
              if (_statusMessage != null) ...<Widget>[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.error_outline_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _statusMessage!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              // Tombol fallback PIN / Pola Perangkat
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isAuthenticating
                      ? null
                      : () => _authenticate(biometricOnly: false),
                  icon: const Icon(Icons.pin_outlined, size: 20),
                  label: const Text('Gunakan PIN / Pola Perangkat'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70, width: 1.4),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
