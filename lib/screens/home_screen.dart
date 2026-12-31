import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/catatan.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/note_card.dart';
import 'note_detail_screen.dart';
import 'note_editor_screen.dart';

enum _PeriodFilter { semua, hariIni, mingguIni, pilihTanggal }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Catatan> _allNotes = <Catatan>[];
  bool _isLoading = true;
  String _searchQuery = '';
  _PeriodFilter _activeFilter = _PeriodFilter.semua;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadNotes() async {
    final List<Catatan> notes = await DatabaseHelper.instance.getAllCatatan();
    if (!mounted) return;
    setState(() {
      _allNotes = notes;
      _isLoading = false;
    });
  }

  List<Catatan> get _filteredNotes {
    final DateTime now = DateTime.now();
    final String query = _searchQuery.trim().toLowerCase();

    return _allNotes.where((Catatan note) {
      // Filter teks pencarian
      if (query.isNotEmpty) {
        final bool matchTitle = note.judul.toLowerCase().contains(query);
        final bool matchBody = note.isi.toLowerCase().contains(query);
        if (!matchTitle && !matchBody) return false;
      }

      // Filter periode
      final DateTime created = note.createdAt;
      switch (_activeFilter) {
        case _PeriodFilter.semua:
          return true;
        case _PeriodFilter.hariIni:
          return DateFormatter.isSameDay(created, now);
        case _PeriodFilter.mingguIni:
          return DateFormatter.isSameWeek(created, now);
        case _PeriodFilter.pilihTanggal:
          if (_selectedDate == null) return true;
          return DateFormatter.isSameDay(created, _selectedDate!);
      }
    }).toList();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
      locale: const Locale('id', 'ID'),
      helpText: 'Pilih tanggal catatan',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _activeFilter = _PeriodFilter.pilihTanggal;
      });
    }
  }

  Future<void> openNewNoteEditor() async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const NoteEditorScreen(),
      ),
    );
    if (changed == true) {
      await loadNotes();
    }
  }

  Future<void> _openDetail(Catatan note) async {
    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => NoteDetailScreen(catatan: note),
      ),
    );
    if (changed == true) {
      await loadNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color secondaryText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final Color chipSelectedBg = isDark
        ? AppColors.primaryLightDark
        : AppColors.primaryLight;
    final Color chipSelectedFg = isDark
        ? const Color(0xFFAAD8D3)
        : AppColors.primary;

    final List<Catatan> filtered = _filteredNotes;
    final bool hasActiveSearchOrFilter =
        _searchQuery.trim().isNotEmpty || _activeFilter != _PeriodFilter.semua;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Header: judul & tanggal hari ini
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Catatan Harian',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormatter.fullDayDate(DateTime.now()),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          ),
          // Kolom pencarian real-time
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              onChanged: (String value) {
                setState(() => _searchQuery = value);
              },
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari judul atau isi catatan...',
                prefixIcon: Icon(Icons.search_rounded, color: secondaryText),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: Icon(Icons.close_rounded, color: secondaryText),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Chip filter periode
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: <Widget>[
                _buildFilterChip(
                  label: 'Semua',
                  selected: _activeFilter == _PeriodFilter.semua,
                  selectedBg: chipSelectedBg,
                  selectedFg: chipSelectedFg,
                  onSelected: () => setState(() {
                    _activeFilter = _PeriodFilter.semua;
                    _selectedDate = null;
                  }),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Hari ini',
                  selected: _activeFilter == _PeriodFilter.hariIni,
                  selectedBg: chipSelectedBg,
                  selectedFg: chipSelectedFg,
                  onSelected: () => setState(() {
                    _activeFilter = _PeriodFilter.hariIni;
                    _selectedDate = null;
                  }),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Minggu ini',
                  selected: _activeFilter == _PeriodFilter.mingguIni,
                  selectedBg: chipSelectedBg,
                  selectedFg: chipSelectedFg,
                  onSelected: () => setState(() {
                    _activeFilter = _PeriodFilter.mingguIni;
                    _selectedDate = null;
                  }),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: _activeFilter == _PeriodFilter.pilihTanggal &&
                          _selectedDate != null
                      ? DateFormatter.shortDate(_selectedDate!)
                      : 'Pilih tanggal',
                  icon: Icons.calendar_today_outlined,
                  selected: _activeFilter == _PeriodFilter.pilihTanggal,
                  selectedBg: chipSelectedBg,
                  selectedFg: chipSelectedFg,
                  onSelected: _pickDate,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Daftar catatan
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? _buildEmptyState(
                        isDark: isDark,
                        hasFilter: hasActiveSearchOrFilter,
                      )
                    : RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: loadNotes,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (BuildContext context, int index) {
                            final Catatan note = filtered[index];
                            return NoteCard(
                              catatan: note,
                              onTap: () => _openDetail(note),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required Color selectedBg,
    required Color selectedFg,
    required VoidCallback onSelected,
    IconData? icon,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(
              icon,
              size: 15,
              color: selected
                  ? selectedFg
                  : (isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight),
            ),
            const SizedBox(width: 6),
          ],
          Text(label),
        ],
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: selectedBg,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      side: BorderSide(
        color: selected
            ? Colors.transparent
            : (isDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.1)),
      ),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        color: selected
            ? selectedFg
            : (isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (_) => onSelected(),
    );
  }

  Widget _buildEmptyState({required bool isDark, required bool hasFilter}) {
    final Color secondaryText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final Color badgeBg = isDark
        ? AppColors.primaryLightDark
        : AppColors.primaryLight;
    final Color badgeFg = isDark ? const Color(0xFFAAD8D3) : AppColors.primary;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: badgeBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasFilter
                    ? Icons.search_off_rounded
                    : Icons.note_alt_outlined,
                size: 36,
                color: badgeFg,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasFilter
                  ? 'Catatan tidak ditemukan'
                  : 'Belum ada catatan',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasFilter
                  ? 'Coba ubah kata kunci pencarian atau pilih periode lain.'
                  : 'Ketuk tombol + di kanan bawah untuk mulai menulis catatan harian pertamamu.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: secondaryText,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
