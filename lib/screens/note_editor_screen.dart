import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/catatan.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, this.existingNote});

  final Catatan? existingNote;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  static const int _maxTitleLength = 80;
  static const int _maxBodyLength = 2000;

  late final TextEditingController _judulController;
  late final TextEditingController _isiController;
  late final DateTime _displayDate;

  String? _judulError;
  String? _isiError;
  bool _isSaving = false;

  bool get _isEditMode => widget.existingNote != null;

  @override
  void initState() {
    super.initState();
    _judulController = TextEditingController(
      text: widget.existingNote?.judul ?? '',
    );
    _isiController = TextEditingController(
      text: widget.existingNote?.isi ?? '',
    );
    _displayDate = widget.existingNote?.createdAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _judulController.dispose();
    _isiController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (_isSaving) return;

    final String judul = _judulController.text.trim();
    final String isi = _isiController.text.trim();

    setState(() {
      _judulError = judul.isEmpty ? 'Judul catatan tidak boleh kosong' : null;
      _isiError = isi.isEmpty ? 'Isi catatan tidak boleh kosong' : null;
    });

    if (_judulError != null || _isiError != null) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      final String nowIso = Catatan.toIsoString(DateTime.now());
      if (_isEditMode) {
        final Catatan updated = widget.existingNote!.copyWith(
          judul: judul,
          isi: isi,
          diubahPada: nowIso,
        );
        await DatabaseHelper.instance.updateCatatan(updated);
      } else {
        final Catatan newNote = Catatan(
          judul: judul,
          isi: isi,
          dibuatPada: Catatan.toIsoString(_displayDate),
          diubahPada: null,
        );
        await DatabaseHelper.instance.insertCatatan(newNote);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Catatan berhasil diperbarui'
                : 'Catatan berhasil disimpan',
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan catatan. Silakan coba lagi.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color secondaryText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final Color badgeBg = isDark
        ? AppColors.primaryLightDark
        : AppColors.primaryLight;
    final Color badgeFg = isDark ? const Color(0xFFAAD8D3) : AppColors.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditMode ? 'Ubah Catatan' : 'Catatan Baru',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: _isSaving ? null : _saveNote,
            style: TextButton.styleFrom(
              foregroundColor: isDark
                  ? const Color(0xFF9AD0CA)
                  : AppColors.primary,
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Simpan'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Tanggal & waktu otomatis (read-only)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 15,
                            color: badgeFg,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            DateFormatter.dateAndTime(_displayDate),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: badgeFg,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Label & Input Judul
                    Text(
                      'Judul',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _judulController,
                      maxLength: _maxTitleLength,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) {
                        if (_judulError != null) {
                          setState(() => _judulError = null);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Tulis judul catatan...',
                        errorText: _judulError,
                        counterStyle: TextStyle(
                          fontSize: 12,
                          color: secondaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Label & Input Isi Catatan
                    Text(
                      'Isi Catatan',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _isiController,
                      maxLength: _maxBodyLength,
                      minLines: 8,
                      maxLines: 14,
                      textCapitalization: TextCapitalization.sentences,
                      keyboardType: TextInputType.multiline,
                      textAlignVertical: TextAlignVertical.top,
                      onChanged: (_) {
                        if (_isiError != null) {
                          setState(() => _isiError = null);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Tulis cerita atau catatanmu hari ini...',
                        errorText: _isiError,
                        alignLabelWithHint: true,
                        counterStyle: TextStyle(
                          fontSize: 12,
                          color: secondaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Keterangan teks saja
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: secondaryText,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Catatan hanya berisi teks, tanpa lampiran foto',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Tombol penuh Simpan Catatan di bawah
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.backgroundDark
                    : AppColors.backgroundLight,
                border: Border(
                  top: BorderSide(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.06),
                  ),
                ),
              ),
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveNote,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Simpan Catatan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
