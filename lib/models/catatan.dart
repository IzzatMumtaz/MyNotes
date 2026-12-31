class Catatan {
  const Catatan({
    this.id,
    required this.judul,
    required this.isi,
    required this.dibuatPada,
    this.diubahPada,
  });

  final int? id;
  final String judul;
  final String isi;
  final String dibuatPada; // ISO 8601, e.g. 2026-11-27T09:15:00
  final String? diubahPada;

  DateTime get createdAt => DateTime.tryParse(dibuatPada) ?? DateTime.now();

  DateTime? get updatedAt {
    if (diubahPada == null || diubahPada!.isEmpty) return null;
    return DateTime.tryParse(diubahPada!);
  }

  Catatan copyWith({
    int? id,
    String? judul,
    String? isi,
    String? dibuatPada,
    String? diubahPada,
  }) {
    return Catatan(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      isi: isi ?? this.isi,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (id != null) 'id': id,
      'judul': judul,
      'isi': isi,
      'dibuat_pada': dibuatPada,
      'diubah_pada': diubahPada,
    };
  }

  factory Catatan.fromMap(Map<String, dynamic> map) {
    return Catatan(
      id: map['id'] as int?,
      judul: (map['judul'] as String?) ?? '',
      isi: (map['isi'] as String?) ?? '',
      dibuatPada: (map['dibuat_pada'] as String?) ?? '',
      diubahPada: map['diubah_pada'] as String?,
    );
  }

  /// Format DateTime ke ISO 8601 tanpa milidetik agar rapi (contoh: 2026-11-27T09:15:00)
  static String toIsoString(DateTime dateTime) {
    final String y = dateTime.year.toString().padLeft(4, '0');
    final String m = dateTime.month.toString().padLeft(2, '0');
    final String d = dateTime.day.toString().padLeft(2, '0');
    final String h = dateTime.hour.toString().padLeft(2, '0');
    final String min = dateTime.minute.toString().padLeft(2, '0');
    final String s = dateTime.second.toString().padLeft(2, '0');
    return '$y-$m-${d}T$h:$min:$s';
  }
}
