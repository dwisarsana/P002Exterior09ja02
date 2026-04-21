import 'package:flutter/material.dart';

class ExteriorMood {
  final String id;
  final String name;
  final String description;
  final List<Color> gradientColors;
  final String icon;

  const ExteriorMood({
    required this.id,
    required this.name,
    required this.description,
    required this.gradientColors,
    required this.icon,
  });
}

const List<ExteriorMood> mockMoods = [
  ExteriorMood(
    id: 'morning',
    name: 'Morning Soft',
    description: 'Gentle, cool morning light.',
    gradientColors: [Color(0xFFE0F7FA), Color(0xFFB2EBF2)],
    icon: '☀️',
  ),
  ExteriorMood(
    id: 'golden',
    name: 'Golden Hour',
    description: 'Warm, amber sunset glow.',
    gradientColors: [Color(0xFFFFECB3), Color(0xFFFFCC80)],
    icon: '🌅',
  ),
  ExteriorMood(
    id: 'rainy',
    name: 'Rainy Cozy',
    description: 'Soft, diffused light for reading.',
    gradientColors: [Color(0xFFCFD8DC), Color(0xFF90A4AE)],
    icon: '🌧️',
  ),
  ExteriorMood(
    id: 'night',
    name: 'Night Lamp',
    description: 'Intimate, warm artificial light.',
    gradientColors: [Color(0xFF3E2723), Color(0xFF5D4037)],
    icon: '💡',
  ),
  ExteriorMood(
    id: 'sunset',
    name: 'Sunset Romantic',
    description: 'Deep oranges and purples.',
    gradientColors: [Color(0xFFFFAB91), Color(0xFFCE93D8)],
    icon: '🌇',
  ),
];
