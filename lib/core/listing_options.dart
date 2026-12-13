abstract final class ListingOptions {
  static const List<String> categories = [
    'Buku & Referensi',
    'Furnitur Kos',
    'Elektronik',
    'Alat Perkuliahan',
  ];

  static const List<String> conditions = [
    'Baru',
    'Sangat Baik',
    'Baik',
    'Cukup',
  ];

  static const String defaultCondition = 'Sangat Baik';

  static const Map<String, String> _conditionLabels = {
    'Baru': 'Baru (Segel / Belum Terpakai)',
    'Sangat Baik': 'Sangat Baik (Grade A)',
    'Baik': 'Baik (Grade B)',
    'Cukup': 'Cukup (Grade C)',
  };

  static String conditionLabel(String value) =>
      _conditionLabels[value] ?? value;

  static String normalizeCondition(String value) {
    for (final c in conditions) {
      if (value == c || value.startsWith('$c ')) return c;
    }
    return defaultCondition;
  }

  static String normalizeCategory(String value) {
    if (categories.contains(value)) return value;
    if (value.startsWith('Elektronik')) return 'Elektronik';
    return categories.first;
  }
}
