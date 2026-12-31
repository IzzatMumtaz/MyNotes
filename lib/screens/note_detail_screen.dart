import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/catatan.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/delete_confirm_dialog.dart';
import 'note_editor_screen.dart';

class NoteDetailScreen extends StatefulWidget {
  const NoteDetailScreen({super.key, required this.catatan});

  final Catatan catatan;

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late Catatan _catatan;
  bool _hasChanged = false;

  @override
  void initState() {
    super.initState();
    _catatan = widget.catatan;
  }

  Future<void> _editNote() async {
    final bool? updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => NoteEditorScreen(existingNote: _catatan),
      ),
    );

    if (updated == true && _catatan.id != null) {
      final Catatan? refreshed = await DatabaseHelper.instance.getCatatanById(
        _catatan.id!,
      );
      if (!mounted) return;
      if (refreshed != null) {
        setState(() {
          _catatan = refreshed;
          _hasChanged = true;
        });
      }
    }
  }

  Future<void> _deleteNote() async {
    final bool confirmed = await DeleteConfirmDialog.show(
      context,
      judul: _catatan.judul,
    );

    if (!confirmed || _catatan.id == null) return;

    await DatabaseHelper.instance.deleteCatatan(_catatan.id!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Catatan berhasil dihapus'),
        backgroundColor: AppColors.primary,
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color secondaryText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final Color primaryTint = isDark
        ? const Color(0xFF9AD0CA)
        : AppColors.primary;
    final Color errorColor = isDark ? const Color(0xFFE05A5A) : AppColors.error;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          Navigator.of(context).pop(_hasChanged);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Kembali',
            onPressed: () => Navigator.of(context).pop(_hasChanged),
          ),
          actions: <Widget>[
            TextButton.icon(
              onPressed: _editNote,
              icon: const Icon(Icons.edit_outlined, size: 19),
              label: const Text('Ubah'),
              style: TextButton.styleFrom(
                foregroundColor: primaryTint,
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            TextButton.icon(
              onPressed: _deleteNote,
              icon: const Icon(Icons.delete_outline_rounded, size: 19),
              label: const Text('Hapus'),
              style: TextButton.styleFrom(
                foregroundColor: errorColor,
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Judul besar
                Text(
                  _catatan.judul,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 12),
                // Informasi tanggal & jam pembuatan
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: secondaryText,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Dibuat ${DateFormatter.dateAndTime(_catatan.createdAt)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: secondaryText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                if (_catatan.updatedAt != null) ...<Widget>[
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.edit_calendar_outlined,
                        size: 16,
                        color: secondaryText,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Terakhir diubah ${DateFormatter.dateAndTime(_catatan.updatedAt!)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: secondaryText,
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 20),
                // Isi catatan lengkap
                SelectableText(
                  _catatan.isi,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    height: 1.65,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
