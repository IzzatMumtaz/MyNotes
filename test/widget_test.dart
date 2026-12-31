import 'package:flutter_test/flutter_test.dart';
import 'package:mynotes/models/catatan.dart';
import 'package:mynotes/utils/date_formatter.dart';

void main() {
  test('Catatan toMap and fromMap preserve all fields', () {
    final Catatan original = Catatan(
      id: 1,
      judul: 'Catatan Pagi',
      isi: 'Menyelesaikan tugas kuliah hari ini.',
      dibuatPada: '2026-11-27T09:15:00',
      diubahPada: '2026-11-27T10:30:00',
    );

    final Map<String, dynamic> map = original.toMap();
    final Catatan restored = Catatan.fromMap(map);

    expect(restored.id, original.id);
    expect(restored.judul, original.judul);
    expect(restored.isi, original.isi);
    expect(restored.dibuatPada, original.dibuatPada);
    expect(restored.diubahPada, original.diubahPada);
  });

  test('Catatan.toIsoString formats without milliseconds', () {
    final DateTime dt = DateTime(2026, 11, 27, 9, 15, 0);
    expect(Catatan.toIsoString(dt), '2026-11-27T09:15:00');
  });

  test('DateFormatter formats time correctly', () {
    final DateTime dt = DateTime(2026, 11, 27, 9, 5, 0);
    expect(DateFormatter.timeOnly(dt), '09.05');
  });
}
