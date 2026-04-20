class CafeStyle {
  final String id;
  final String name;
  final String imageUrl;

  const CafeStyle({
    required this.id,
    required this.name,
    required this.imageUrl,
  });
}

const List<CafeStyle> mockCafeStyles = [
  CafeStyle(
    id: 'rustic',
    name: 'Rustic Warmth',
    imageUrl:
        'https://images.unsplash.com/photo-1559925393-8be0ec4767c8?q=80&w=800&auto=format&fit=crop',
  ),
  CafeStyle(
    id: 'minimal',
    name: 'Minimal Clean',
    imageUrl:
        'https://images.unsplash.com/photo-1554118811-1e0d58224f24?q=80&w=800&auto=format&fit=crop',
  ),
  CafeStyle(
    id: 'vintage',
    name: 'Vintage European',
    imageUrl:
        'https://images.unsplash.com/photo-1445116572660-236099ec97a0?q=80&w=800&auto=format&fit=crop',
  ),
  CafeStyle(
    id: 'industrial',
    name: 'Industrial Chic',
    imageUrl:
        'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?q=80&w=800&auto=format&fit=crop',
  ),
  CafeStyle(
    id: 'cozy',
    name: 'Cozy Corner',
    imageUrl:
        'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?q=80&w=800&auto=format&fit=crop',
  ),
];
