import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:exterior_ai/mock/mock_exterior_styles.dart';
import 'package:exterior_ai/widgets/cinematic_fade_switcher.dart';
import 'package:exterior_ai/widgets/glow_button.dart';
import 'package:exterior_ai/features/production/production_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentHeroIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startHeroCycle();
  }

  void _startHeroCycle() {
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        setState(() {
          _currentHeroIndex = (_currentHeroIndex + 1) % mockExteriorStyles.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _navigateToProduction(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const ProductionScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentStyle = mockExteriorStyles[_currentHeroIndex];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Gap(16),
              // Header
              Text(
                'Design Your\nDream Café',
                style: theme.textTheme.displayLarge,
              ).animate().fadeIn(duration: 600.ms).moveY(begin: 10, end: 0),
              
              const Gap(8),
              Text(
                'Craft warmth, light, and atmosphere.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.textTheme.bodyLarge?.color?.withValues(alpha: 0.7),
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 600.ms),

              const Gap(32),

              // Hero Panel
              GestureDetector(
                onTap: () => _navigateToProduction(context),
                child: CinematicFadeSwitcher(
                  child: Container(
                    key: ValueKey(currentStyle.id),
                    height: 380,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      image: DecorationImage(
                        image: NetworkImage(currentStyle.imageUrl),
                        fit: BoxFit.cover,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Warm Gradient Overlay
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(32),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.1),
                                Colors.black.withValues(alpha: 0.6),
                              ],
                            ),
                          ),
                        ),
                        // Label
                        Positioned(
                          bottom: 24,
                          left: 24,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.3),
                                    width: 0.5,
                                  ),
                                ),
                                child: Text(
                                  'Golden Hour',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              const Gap(8),
                              Text(
                                currentStyle.name,
                                style: theme.textTheme.displayMedium?.copyWith(
                                  color: Colors.white,
                                  fontSize: 22,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const Gap(40),

              // Style Shortcuts
              Text(
                'Styles',
                style: theme.textTheme.labelLarge,
              ).animate().fadeIn(delay: 400.ms),
              
              const Gap(16),
              
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: mockExteriorStyles.map((style) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: GestureDetector(
                        onTap: () {
                          // Could pre-select style and nav
                          _navigateToProduction(context);
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                image: DecorationImage(
                                  image: NetworkImage(style.imageUrl),
                                  fit: BoxFit.cover,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                            ),
                            const Gap(8),
                            Text(
                              style.name.split(' ').first,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.1, end: 0),
              ),

              const Gap(40),

              // Action Button
              Center(
                child: GlowButton(
                  text: 'Start Crafting',
                  onPressed: () => _navigateToProduction(context),
                  width: 200,
                ),
              ).animate().fadeIn(delay: 600.ms).scale(),
              
              const Gap(40),
            ],
          ),
        ),
      ),
    );
  }
}
