class HistoryItem {
  final String id;
  final DateTime date;
  final String imageUrl;
  final String? localImagePath; // local device path for uploaded before image
  final String? originalImageUrl; // network URL fallback (for old/mock items)
  final String styleName;
  final String moodName;

  const HistoryItem({
    required this.id,
    required this.date,
    required this.imageUrl,
    this.localImagePath,
    this.originalImageUrl,
    required this.styleName,
    required this.moodName,
  });
}

final List<HistoryItem> mockHistoryItems = [
  HistoryItem(
    id: '1',
    date: DateTime.now().subtract(const Duration(days: 2)),
    imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?q=80&w=800&auto=format&fit=crop',
    originalImageUrl: 'https://images.unsplash.com/photo-1584875326792-7472dd58153c?q=80&w=800&auto=format&fit=crop',
    styleName: 'Rustic Wood',
    moodName: 'Golden Hour',
  ),
  HistoryItem(
    id: '2',
    date: DateTime.now().subtract(const Duration(days: 5)),
    imageUrl: 'https://images.unsplash.com/photo-1559925393-8be0ec4767c8?q=80&w=800&auto=format&fit=crop',
    styleName: 'Vintage Classic',
    moodName: 'Rainy Cozy',
  ),
  HistoryItem(
    id: '3',
    date: DateTime.now().subtract(const Duration(days: 10)),
    imageUrl: 'https://images.unsplash.com/photo-1521017432531-fbd92d768814?q=80&w=800&auto=format&fit=crop',
    styleName: 'Modern Artisan',
    moodName: 'Morning Soft',
  ),
];
