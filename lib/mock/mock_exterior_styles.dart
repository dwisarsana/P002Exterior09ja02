class ExteriorStyle {
  final String id;
  final String name;
  final String imageUrl;

  const ExteriorStyle({
    required this.id,
    required this.name,
    required this.imageUrl,
  });
}

const List<ExteriorStyle> mockExteriorStyles = [
  ExteriorStyle(
    id: 'modern_farmhouse',
    name: 'Modern Farmhouse',
    imageUrl:
        'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?q=80&w=800&auto=format&fit=crop',
  ),
  ExteriorStyle(
    id: 'minimal_modern',
    name: 'Minimal Clean',
    imageUrl:
        'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?q=80&w=800&auto=format&fit=crop',
  ),
  ExteriorStyle(
    id: 'craftsman',
    name: 'Craftsman Charm',
    imageUrl:
        'https://images.unsplash.com/photo-1576941089067-2de3c901e126?q=80&w=800&auto=format&fit=crop',
  ),
  ExteriorStyle(
    id: 'mediterranean',
    name: 'Mediterranean Villa',
    imageUrl:
        'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?q=80&w=800&auto=format&fit=crop',
  ),
  ExteriorStyle(
    id: 'contemporary',
    name: 'Contemporary Bold',
    imageUrl:
        'https://images.unsplash.com/photo-1583608205776-bfd35f0d9f83?q=80&w=800&auto=format&fit=crop',
  ),
];