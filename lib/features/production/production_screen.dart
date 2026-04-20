import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:coffee_ai/mock/mock_moods.dart';
import 'package:coffee_ai/widgets/ambience_slider.dart';
import 'package:coffee_ai/widgets/cinematic_fade_switcher.dart';
import 'package:coffee_ai/widgets/glow_button.dart';
import 'package:coffee_ai/widgets/mood_selector_tile.dart';
import 'package:coffee_ai/widgets/warm_glass_container.dart';
import 'package:coffee_ai/widgets/step_progress_indicator.dart';
import 'package:coffee_ai/widgets/style_option_card.dart';
import 'package:coffee_ai/widgets/processing_particle_effect.dart';
import 'package:coffee_ai/features/result/result_screen.dart';
import 'package:coffee_ai/replicate_nano_banana_service_multi.dart';
import 'package:coffee_ai/src/constant.dart';

class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen>
    with TickerProviderStateMixin {
  int _currentStep = 0;
  final int _totalSteps = 4;

  // Step 1 - real image file
  File? _selectedImageFile;
  bool _isImageLoading = false;
  final _imagePicker = ImagePicker();

  // Step 2
  String? _selectedMoodId;
  CafeMood? get _selectedMood => _selectedMoodId != null
      ? mockMoods.firstWhere(
          (m) => m.id == _selectedMoodId,
          orElse: () => mockMoods.first,
        )
      : null;

  // Step 3 - Detailed Interior Options
  String _selectedFurnitureType = 'Wooden Rustic';
  String _wallTexture = 'Exposed Brick';
  String _lightingStyle = 'Warm Edison Bulbs';
  String _colorPalette = 'Earth Tones';
  String _seatingLayout = 'Mixed Cozy';
  String _decorElements = 'Artisan Coffee Art';
  String _plantStyle = 'Hanging Pothos';
  String _ceilingStyle = 'Exposed Beams';
  String _floorStyle = 'Aged Hardwood';
  String _counterStyle = 'Live Edge Wood';
  double _ambienceIntensity = 0.5;
  double _naturalLightLevel = 0.7;
  double _vintageLevel = 0.3;

  final Map<String, List<StyleOption>> _styleCategories = {
    'Furniture Style': [
      StyleOption('Wooden Rustic', Icons.weekend, '🪵', 'Handcrafted wooden tables with natural grain and warm patina'),
      StyleOption('Minimal Modern', Icons.view_agenda, '🔲', 'Clean lines, matte finishes, Scandinavian-inspired simplicity'),
      StyleOption('Vintage European', Icons.chair, '🪑', 'Ornate bistro chairs, marble tops, Parisian charm'),
      StyleOption('Industrial Metal', Icons.factory, '⚙️', 'Steel frames, riveted details, raw mechanical beauty'),
      StyleOption('Soft Sofa Lounge', Icons.airline_seat_recline_normal, '🛋️', 'Plush velvet sofas, deep cushions, living room comfort'),
      StyleOption('Japanese Minimalist', Icons.spa, '🎋', 'Low tables, tatami elements, zen simplicity'),
      StyleOption('Mid-Century Modern', Icons.event_seat, '💺', 'Iconic 60s silhouettes, tapered legs, retro elegance'),
      StyleOption('Bohemian Eclectic', Icons.auto_awesome, '🎨', 'Mixed patterns, colorful textiles, global influences'),
    ],
    'Wall Treatment': [
      StyleOption('Exposed Brick', Icons.grid_on, '🧱', 'Raw red brick with weathered mortar, urban loft character'),
      StyleOption('Warm Plaster', Icons.format_paint, '🎨', 'Hand-troweled plaster in terracotta or sand tones'),
      StyleOption('Concrete Neutral', Icons.square, '🏗️', 'Polished concrete with subtle aggregate texture'),
      StyleOption('Wooden Panel', Icons.view_column, '🪵', 'Reclaimed wood planks with natural variation'),
      StyleOption('Gallery White', Icons.crop_square, '🖼️', 'Clean white walls perfect for art display'),
      StyleOption('Dark Moody', Icons.dark_mode, '🌑', 'Deep charcoal or navy, dramatic and intimate'),
      StyleOption('Botanical Wallpaper', Icons.local_florist, '🌿', 'Lush tropical or botanical print feature wall'),
      StyleOption('Textured Stone', Icons.landscape, '🪨', 'Natural stone veneer, earthy and grounding'),
    ],
    'Lighting Design': [
      StyleOption('Warm Edison Bulbs', Icons.lightbulb, '💡', 'Exposed filament bulbs on fabric cords, amber glow'),
      StyleOption('Pendant Clusters', Icons.light, '🔮', 'Grouped glass pendants at varying heights'),
      StyleOption('Hidden Cove Lighting', Icons.wb_twilight, '✨', 'Indirect LED strips in ceiling coves, soft wash'),
      StyleOption('Lantern & Candle', Icons.local_fire_department, '🕯️', 'Metal lanterns with real or LED candles'),
      StyleOption('Neon Accent', Icons.flash_on, '💜', 'Custom neon signs with motivational coffee quotes'),
      StyleOption('Skylight Natural', Icons.wb_sunny, '☀️', 'Maximized natural light through skylights'),
      StyleOption('Paper Lanterns', Icons.bubble_chart, '🏮', 'Delicate paper or rice lanterns, Asian-inspired'),
      StyleOption('Track Spotlights', Icons.highlight, '🔦', 'Directional spots highlighting art and textures'),
    ],
    'Color Palette': [
      StyleOption('Earth Tones', Icons.palette, '🤎', 'Warm browns, terracotta, olive, and cream'),
      StyleOption('Monochrome', Icons.contrast, '🖤', 'Sophisticated blacks, whites, and grays'),
      StyleOption('Sage & Sand', Icons.grass, '🌿', 'Muted greens with sandy neutrals, calming'),
      StyleOption('Dusty Rose', Icons.favorite, '🌸', 'Soft pinks, blush tones with gold accents'),
      StyleOption('Ocean Breeze', Icons.water, '🌊', 'Coastal blues, seafoam, and driftwood tones'),
      StyleOption('Sunset Warm', Icons.wb_twilight, '🌅', 'Orange, amber, golden yellow, fiery red'),
      StyleOption('Forest Deep', Icons.forest, '🌲', 'Deep greens, moss, bark brown, mushroom'),
      StyleOption('Nordic Cool', Icons.ac_unit, '❄️', 'Pale blues, white birch, light gray, ice'),
    ],
    'Seating Layout': [
      StyleOption('Mixed Cozy', Icons.groups, '👥', 'Variety of 2-tops, group tables, and lounge areas'),
      StyleOption('Bar Counter Focus', Icons.table_bar, '🍸', 'Long bar with stools facing the barista show'),
      StyleOption('Window Nooks', Icons.window, '🪟', 'Intimate window-side seats with cushions'),
      StyleOption('Communal Tables', Icons.table_restaurant, '🤝', 'Large shared tables for community feel'),
      StyleOption('Private Pods', Icons.meeting_room, '🫣', 'Semi-enclosed booths for privacy and focus'),
      StyleOption('Outdoor Terrace', Icons.deck, '🌤️', 'Al fresco seating with umbrellas or pergola'),
    ],
    'Decor & Details': [
      StyleOption('Artisan Coffee Art', Icons.coffee, '☕', 'Vintage coffee posters, bean displays, brewing art'),
      StyleOption('Book Wall Library', Icons.menu_book, '📚', 'Floor-to-ceiling bookshelves, reading nook'),
      StyleOption('Vinyl & Music', Icons.music_note, '🎵', 'Record player corner, album art on walls'),
      StyleOption('Ceramic & Pottery', Icons.emoji_objects, '🏺', 'Handmade mugs displayed, artisan pottery'),
      StyleOption('Travel & Maps', Icons.map, '🗺️', 'World maps, vintage suitcases, passport stamps'),
      StyleOption('Minimalist Zen', Icons.self_improvement, '🧘', 'Clean surfaces, single statement pieces'),
      StyleOption('Chalkboard Menu', Icons.edit, '📝', 'Hand-lettered chalk menus and daily specials'),
      StyleOption('Photography Wall', Icons.photo_camera, '📸', 'Black and white photography gallery'),
    ],
    'Plants & Greenery': [
      StyleOption('Hanging Pothos', Icons.yard, '🌿', 'Cascading vines from ceiling hooks and shelves'),
      StyleOption('Succulent Garden', Icons.local_florist, '🪴', 'Table-top succulent arrangements in ceramic pots'),
      StyleOption('Vertical Garden', Icons.grid_view, '🌱', 'Living wall of herbs and ferns, dramatic focal point'),
      StyleOption('Fiddle Leaf Statement', Icons.park, '🌳', 'Large fiddle leaf fig trees as natural sculptures'),
      StyleOption('Dried Botanicals', Icons.eco, '🌾', 'Pampas grass, dried eucalyptus, preserved arrangements'),
      StyleOption('Herb Window Box', Icons.grass, '🌿', 'Fresh herbs growing in window planters'),
      StyleOption('No Plants', Icons.block, '❌', 'Clean, plant-free aesthetic'),
    ],
    'Ceiling Treatment': [
      StyleOption('Exposed Beams', Icons.view_stream, '🪵', 'Rustic wooden beams showing architectural bones'),
      StyleOption('Tin Tiles', Icons.grid_4x4, '✨', 'Pressed tin ceiling tiles, vintage character'),
      StyleOption('Open Ductwork', Icons.air, '🔧', 'Exposed HVAC ducts painted matte black'),
      StyleOption('Fabric Draping', Icons.curtains, '🎪', 'Flowing fabric canopy, bohemian market feel'),
      StyleOption('Clean White', Icons.crop_square, '⬜', 'Simple painted ceiling, focus on furnishings'),
      StyleOption('Green Canopy', Icons.forest, '🌿', 'Trailing plants creating a natural ceiling garden'),
    ],
    'Floor Material': [
      StyleOption('Aged Hardwood', Icons.view_module, '🪵', 'Wide plank hardwood with rich patina and character'),
      StyleOption('Patterned Tile', Icons.view_quilt, '🔷', 'Moroccan or geometric cement tiles, statement floor'),
      StyleOption('Polished Concrete', Icons.square, '🏗️', 'Sealed concrete with subtle shine, industrial clean'),
      StyleOption('Herringbone Parquet', Icons.view_list, '🔶', 'Classic herringbone pattern in warm oak tones'),
      StyleOption('Terracotta Rustic', Icons.circle, '🟤', 'Hand-fired clay tiles, Mediterranean warmth'),
      StyleOption('Dark Slate', Icons.rectangle, '⬛', 'Natural slate stone, moody and sophisticated'),
    ],
    'Counter & Bar Style': [
      StyleOption('Live Edge Wood', Icons.nature, '🪵', 'Natural edge slab counter showing raw wood beauty'),
      StyleOption('Marble Elegance', Icons.diamond, '💎', 'Carrara or Calacatta marble, luxurious veining'),
      StyleOption('Copper Top', Icons.blur_circular, '🟤', 'Hammered copper surface developing patina over time'),
      StyleOption('Concrete Pour', Icons.view_agenda, '🏗️', 'Poured concrete with aggregate, modern industrial'),
      StyleOption('Butcher Block', Icons.grid_on, '🔲', 'Thick maple butcher block, warm and functional'),
      StyleOption('Ceramic Tile Mosaic', Icons.apps, '🟦', 'Hand-laid tile mosaic with artisan patterns'),
    ],
  };

  // Step 4 (Processing)
  int _processingStage = 0;
  double _processingProgress = 0.0;
  Timer? _progressTimer;
  final List<Map<String, dynamic>> _processingMessages = [
    {'text': 'Analyzing your space dimensions...', 'icon': '📐'},
    {'text': 'Mapping furniture placement...', 'icon': '🪑'},
    {'text': 'Balancing warm tones & shadows...', 'icon': '🎨'},
    {'text': 'Layering texture details...', 'icon': '✨'},
    {'text': 'Enhancing atmospheric depth...', 'icon': '💡'},
    {'text': 'Crafting your dream café...', 'icon': '☕'},
  ];

  late AnimationController _bgAnimController;
  String? _errorMessage;
  final _service = ReplicateNanoBananaService();

  @override
  void initState() {
    super.initState();
    _bgAnimController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgAnimController.dispose();
    _progressTimer?.cancel();
    _service.dispose();
    super.dispose();
  }

  void _nextStep() {
    HapticFeedback.mediumImpact();
    if (_currentStep == _totalSteps - 1) {
      _startProcessing(); // async, intentionally not awaited here
    } else {
      setState(() {
        _currentStep++;
      });
    }
  }

  Future<void> _showImageSourceSheet(BuildContext ctx) async {
    HapticFeedback.lightImpact();
    await showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final theme = Theme.of(sheetCtx);
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const Gap(20),
                  Text(
                    'Select Photo Source',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Gap(20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSourceTile(
                          sheetCtx,
                          icon: Icons.camera_alt_outlined,
                          label: 'Camera',
                          subtitle: 'Take a photo now',
                          source: ImageSource.camera,
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: _buildSourceTile(
                          sheetCtx,
                          icon: Icons.photo_library_outlined,
                          label: 'Gallery',
                          subtitle: 'Choose from library',
                          source: ImageSource.gallery,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSourceTile(
    BuildContext ctx, {
    required IconData icon,
    required String label,
    required String subtitle,
    required ImageSource source,
  }) {
    final theme = Theme.of(ctx);
    return GestureDetector(
      onTap: () {
        Navigator.of(ctx).pop();
        _pickImage(source);
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.primaryColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.primaryColor.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 36, color: theme.primaryColor),
            const Gap(10),
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Gap(4),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _prevStep() {
    HapticFeedback.lightImpact();
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    HapticFeedback.mediumImpact();
    setState(() => _isImageLoading = true);
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2048,
        maxHeight: 2048,
      );
      if (picked == null) {
        setState(() => _isImageLoading = false);
        return;
      }
      if (mounted) {
        setState(() {
          _selectedImageFile = File(picked.path);
          _isImageLoading = false;
        });
      }
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not access ${source == ImageSource.camera ? 'camera' : 'gallery'}: ${e.message}'),
            backgroundColor: Colors.red[700],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _startProcessing() async {
    if (_selectedImageFile == null) return;

    // --- Premium Check ---
    final isAllowed = await PremiumGate.checkGate(context);
    if (!context.mounted) return;
    if (!isAllowed) return;

    setState(() {
      _currentStep = _totalSteps;
      _processingStage = 0;
      _processingProgress = 0.0;
      _errorMessage = null;
    });

    // --- Progress animation (independent of API) ---
    const tickInterval = 100;
    const progressDuration = 30000; // max 30 sec fake progress cap at 90%
    int elapsed = 0;
    _progressTimer = Timer.periodic(
      const Duration(milliseconds: tickInterval),
      (timer) {
        if (!mounted) { timer.cancel(); return; }
        elapsed += tickInterval;
        final progress = (elapsed / progressDuration).clamp(0.0, 0.9);
        setState(() {
          _processingProgress = progress;
          _processingStage = (progress * _processingMessages.length)
              .floor()
              .clamp(0, _processingMessages.length - 1);
        });
      },
    );

    // --- Build prompt from user selections ---
    final prompt = ReplicateNanoBananaService.buildCoffeeshopPrompt(
      config: {
        'mood': _selectedMood?.name ?? 'Warm Cozy',
        'furniture_style': _selectedFurnitureType,
        'wall_treatment': _wallTexture,
        'lighting_design': _lightingStyle,
        'color_palette': _colorPalette,
        'seating_layout': _seatingLayout,
        'decor_elements': _decorElements,
        'plant_style': _plantStyle,
        'ceiling_style': _ceilingStyle,
        'floor_style': _floorStyle,
        'counter_style': _counterStyle,
        'ambience_intensity': _ambienceIntensity,
        'natural_light_level': _naturalLightLevel,
        'vintage_level': _vintageLevel,
      },
    );

    // --- Call API ---
    try {
      final bytes = await _selectedImageFile!.readAsBytes();
      final resultUrl = await _service.generateMultiBytes(
        images: [bytes],
        prompt: prompt,
        config: GenerationConfig.balanced(),
      );

      _progressTimer?.cancel();
      if (!mounted) return;

      if (resultUrl == null) {
        setState(() {
          _errorMessage = 'Generation failed. Please try again.';
          _currentStep = _totalSteps - 1;
          _processingProgress = 0;
        });
        return;
      }

      // Consume quota or token on success
      await PremiumGate.consumeQuotaOrToken();

      setState(() => _processingProgress = 1.0);
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => ResultScreen(
            localImagePath: _selectedImageFile!.path,
            resultImageUrl: resultUrl,
            styleName: _selectedFurnitureType,
            moodName: _selectedMood?.name ?? 'Golden Hour',
            details: _buildSelectedDetails(),
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 1200),
        ),
      );
    } on UnsafePromptException catch (e) {
      _progressTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _currentStep = _totalSteps - 1;
        _processingProgress = 0;
      });
    } on NetworkException catch (e) {
      _progressTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _currentStep = _totalSteps - 1;
        _processingProgress = 0;
      });
    } catch (e) {
      _progressTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _errorMessage = 'An unexpected error occurred.';
        _currentStep = _totalSteps - 1;
        _processingProgress = 0;
      });
    }
  }

  Map<String, String> _buildSelectedDetails() {
    return {
      'Furniture': _selectedFurnitureType,
      'Wall': _wallTexture,
      'Lighting': _lightingStyle,
      'Colors': _colorPalette,
      'Seating': _seatingLayout,
      'Decor': _decorElements,
      'Plants': _plantStyle,
      'Ceiling': _ceilingStyle,
      'Floor': _floorStyle,
      'Counter': _counterStyle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isProcessing = _currentStep == _totalSteps;

    Color backgroundColor = theme.scaffoldBackgroundColor;
    if (_currentStep >= 1 && _selectedMood != null) {
      backgroundColor = Color.alphaBlend(
        _selectedMood!.gradientColors.first.withValues(alpha: 0.08),
        theme.scaffoldBackgroundColor,
      );
    }
    if (isProcessing) {
      backgroundColor = const Color(0xFF0A0A0F);
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      extendBodyBehindAppBar: true,
      appBar: isProcessing
          ? null
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              leading: _buildBackButton(theme),
              title: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: Text(
                  _getStepTitle(_currentStep),
                  key: ValueKey(_currentStep),
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              centerTitle: true,
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: StepProgressIndicator(
                    currentStep: _currentStep,
                    totalSteps: _totalSteps,
                    stepLabels: const [
                      'Space',
                      'Mood',
                      'Style',
                      'Generate',
                    ],
                  ),
                ),
              ),
            ),
      body: AnimatedBuilder(
        animation: _bgAnimController,
        builder: (context, child) {
          return Stack(
            children: [
              // Animated background gradient orbs
              if (!isProcessing) ...[
                Positioned(
                  top: -100 + sin(_bgAnimController.value * pi * 2) * 30,
                  right: -50,
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          (_selectedMood?.gradientColors.first ??
                                  theme.primaryColor)
                              .withValues(alpha: 0.06),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -80 + cos(_bgAnimController.value * pi * 2) * 20,
                  left: -60,
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          (_selectedMood?.gradientColors.last ??
                                  theme.primaryColor)
                              .withValues(alpha: 0.05),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              SafeArea(
                child: CinematicFadeSwitcher(
                  child: KeyedSubtree(
                    key: ValueKey(_currentStep),
                    child: _buildStepContent(context),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: !isProcessing && _shouldShowNextButton()
          ? _buildBottomBar(context)
          : null,
    );
  }

  Widget _buildBackButton(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Material(
        color: theme.colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _prevStep,
          child: const Padding(
            padding: EdgeInsets.all(8.0),
            child: Icon(Icons.arrow_back_ios_new, size: 18),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final theme = Theme.of(context);
    final isGenerateStep = _currentStep == _totalSteps - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.scaffoldBackgroundColor.withValues(alpha: 0),
            theme.scaffoldBackgroundColor,
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isGenerateStep) ...[
            _buildSelectionSummary(context),
            const Gap(16),
          ],
          // Error banner
          if (_errorMessage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 18),
                  const Gap(10),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _errorMessage = null),
                    child: const Icon(Icons.close, color: Colors.red, size: 16),
                  ),
                ],
              ),
            ),
          ],
          Row(
            children: [
              if (_currentStep > 0)
                Expanded(
                  flex: 1,
                  child: GlowButton(
                    text: 'Back',
                    onPressed: _prevStep,
                    isPrimary: false,
                    height: 52,
                  ),
                ),
              if (_currentStep > 0) const Gap(12),
              Expanded(
                flex: 2,
                child: GlowButton(
                  text: isGenerateStep ? '✨ Generate My Café' : 'Continue',
                  onPressed: _nextStep,
                  height: 56,
                  icon: isGenerateStep ? Icons.auto_awesome : Icons.arrow_forward,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionSummary(BuildContext context) {
    final theme = Theme.of(context);
    final details = _buildSelectedDetails();
    return WarmGlassContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.checklist, size: 18, color: theme.primaryColor),
              const Gap(8),
              Text(
                'Your Selection Summary',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Gap(12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: details.entries.map((e) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.primaryColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  '${e.key}: ${e.value}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 11,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _getStepTitle(int step) {
    switch (step) {
      case 0:
        return 'Capture Your Space';
      case 1:
        return 'Choose the Mood';
      case 2:
        return 'Design Every Detail';
      case 3:
        return 'Review & Generate';
      default:
        return '';
    }
  }

  bool _shouldShowNextButton() {
    if (_currentStep == 0) return _selectedImageFile != null;
    if (_currentStep == 1) return _selectedMoodId != null;
    if (_currentStep >= 2) return true;
    return false;
  }

  Widget _buildStepContent(BuildContext context) {
    switch (_currentStep) {
      case 0:
        return _buildStep1(context);
      case 1:
        return _buildStep2(context);
      case 2:
        return _buildStep3(context);
      case 3:
        return _buildStep4Review(context);
      default:
        if (_currentStep == _totalSteps) return _buildProcessing(context);
        return const SizedBox.shrink();
    }
  }

  // ──────────────────────────────────────────────
  // STEP 1: Capture Space (Enhanced)
  // ──────────────────────────────────────────────
  Widget _buildStep1(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 80, 24, 140),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.primaryColor.withValues(alpha: 0.1),
            ),
            child: Icon(
              Icons.camera_enhance,
              size: 40,
              color: theme.primaryColor,
            ),
          ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
          const Gap(24),
          Text(
            'Show Us Your Space',
            style: theme.textTheme.displayMedium?.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(duration: 500.ms).moveY(begin: 15, end: 0),
          const Gap(8),
          Text(
            'Upload a photo of your room and we\'ll\ntransform it into the café of your dreams.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.textTheme.bodyLarge?.color?.withValues(alpha: 0.6),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 200.ms, duration: 500.ms),
          const Gap(40),
          GestureDetector(
            onTap: () => _showImageSourceSheet(context),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOutCubic,
              height: _selectedImageFile != null ? 320 : 260,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _selectedImageFile != null
                      ? theme.primaryColor.withValues(alpha: 0.5)
                      : theme.colorScheme.outline.withValues(alpha: 0.2),
                  width: _selectedImageFile != null ? 2 : 1.5,
                  strokeAlign: BorderSide.strokeAlignOutside,
                ),
                boxShadow: _selectedImageFile != null
                    ? [
                        BoxShadow(
                          color: theme.primaryColor.withValues(alpha: 0.15),
                          blurRadius: 30,
                          spreadRadius: 5,
                        )
                      ]
                    : [],
              ),
              child: WarmGlassContainer(
                borderRadius: 24,
                child: _isImageLoading
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 40,
                              height: 40,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.primaryColor,
                              ),
                            ),
                            const Gap(16),
                            Text(
                              'Processing image...',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.textTheme.bodyMedium?.color
                                    ?.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      )
                    : _selectedImageFile == null
                        ? _buildUploadPlaceholder(theme)
                        : _buildSelectedImage(theme),
              ),
            ),
          ).animate().fadeIn(delay: 400.ms, duration: 600.ms).scale(
                begin: const Offset(0.95, 0.95),
                end: const Offset(1, 1),
                curve: Curves.easeOutCubic,
              ),
          const Gap(20),
          if (_selectedImageFile == null) ...[
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 24,
              runSpacing: 16,
              children: [
                _buildUploadOption(theme, Icons.camera_alt, 'Camera', ImageSource.camera),
                _buildUploadOption(theme, Icons.photo_library, 'Gallery', ImageSource.gallery),
              ],
            ).animate().fadeIn(delay: 600.ms),
          ],
          if (_selectedImageFile != null)
            Padding(
              padding: const EdgeInsets.only(top: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_awesome,
                      size: 16, color: theme.primaryColor),
                  const Gap(8),
                  Text(
                    'Great photo! Let\'s define the mood.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ).animate().fadeIn().moveY(begin: 10, end: 0),
            ),
        ],
      ),
    );
  }

  Widget _buildUploadPlaceholder(ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.primaryColor.withValues(alpha: 0.08),
            border: Border.all(
              color: theme.primaryColor.withValues(alpha: 0.15),
              width: 2,
            ),
          ),
          child: Icon(
            Icons.add_photo_alternate_outlined,
            size: 44,
            color: theme.primaryColor.withValues(alpha: 0.6),
          ),
        ),
        const Gap(20),
        Text(
          'Tap to Upload Photo',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
        const Gap(6),
        Text(
          'JPG, PNG • Max 10MB',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedImage(ThemeData theme) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Image.file(
            _selectedImageFile!,
            fit: BoxFit.cover,
          ),
        ),
        // Gradient overlay at bottom
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(22),
                bottomRight: Radius.circular(22),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.6),
                ],
              ),
            ),
          ),
        ),
        // Status badge
        Positioned(
          bottom: 16,
          left: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 16),
                Gap(6),
                Text(
                  'Ready to Transform',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Change photo button
        Positioned(
          bottom: 16,
          right: 16,
          child: Material(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _showImageSourceSheet(context),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh, color: Colors.white, size: 16),
                    Gap(6),
                    Text(
                      'Change',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadOption(ThemeData theme, IconData icon, String label,
      [ImageSource? source]) {
    return GestureDetector(
      onTap: () {
        if (source != null) {
          _pickImage(source);
        } else {
          _showImageSourceSheet(context);
        }
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.15),
              ),
            ),
            child: Icon(icon, size: 24, color: theme.primaryColor),
          ),
          const Gap(8),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  // STEP 2: Define Mood (Enhanced)
  // ──────────────────────────────────────────────
  Widget _buildStep2(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 90, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How should your café feel?',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ).animate().fadeIn(),
          const Gap(4),
          Text(
            'Choose the atmosphere that speaks to you',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
            ),
          ).animate().fadeIn(delay: 100.ms),
          const Gap(24),
          // Mood grid with larger cards
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.78,
            ),
            itemCount: mockMoods.length,
            itemBuilder: (context, index) {
              final mood = mockMoods[index];
              final isSelected = _selectedMoodId == mood.id;
              return MoodSelectorTile(
                mood: mood,
                isSelected: isSelected,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedMoodId = mood.id);
                },
              );
            },
          )
              .animate()
              .fadeIn(duration: 500.ms)
              .slideY(begin: 0.05, end: 0, duration: 500.ms),
          const Gap(24),
          // Selected mood preview
          if (_selectedMood != null)
            WarmGlassContainer(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Text(
                    _selectedMood!.icon,
                    style: const TextStyle(fontSize: 36),
                  ),
                  const Gap(16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedMood!.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Gap(4),
                        Text(
                          _selectedMood!.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.7),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.check_circle,
                    color: theme.primaryColor,
                    size: 28,
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: 0.05, end: 0),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  // STEP 3: Interior Character (Massively Enhanced)
  // ──────────────────────────────────────────────
  Widget _buildStep3(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(0, 80, 0, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Design Every Detail',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(4),
                Text(
                  'Customize each element to craft your perfect café',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.textTheme.bodyMedium?.color
                        ?.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(),
          const Gap(24),

          // Each style category section
          _buildStyleSection(
            context,
            title: '🪑 Furniture Style',
            categoryKey: 'Furniture Style',
            selectedValue: _selectedFurnitureType,
            onSelect: (v) => setState(() => _selectedFurnitureType = v),
            delay: 0,
          ),

          _buildStyleSection(
            context,
            title: '🧱 Wall Treatment',
            categoryKey: 'Wall Treatment',
            selectedValue: _wallTexture,
            onSelect: (v) => setState(() => _wallTexture = v),
            delay: 50,
          ),

          _buildStyleSection(
            context,
            title: '💡 Lighting Design',
            categoryKey: 'Lighting Design',
            selectedValue: _lightingStyle,
            onSelect: (v) => setState(() => _lightingStyle = v),
            delay: 100,
          ),

          _buildStyleSection(
            context,
            title: '🎨 Color Palette',
            categoryKey: 'Color Palette',
            selectedValue: _colorPalette,
            onSelect: (v) => setState(() => _colorPalette = v),
            delay: 150,
          ),

          _buildStyleSection(
            context,
            title: '👥 Seating Layout',
            categoryKey: 'Seating Layout',
            selectedValue: _seatingLayout,
            onSelect: (v) => setState(() => _seatingLayout = v),
            delay: 200,
          ),

          _buildStyleSection(
            context,
            title: '☕ Decor & Details',
            categoryKey: 'Decor & Details',
            selectedValue: _decorElements,
            onSelect: (v) => setState(() => _decorElements = v),
            delay: 250,
          ),

          _buildStyleSection(
            context,
            title: '🌿 Plants & Greenery',
            categoryKey: 'Plants & Greenery',
            selectedValue: _plantStyle,
            onSelect: (v) => setState(() => _plantStyle = v),
            delay: 300,
          ),

          _buildStyleSection(
            context,
            title: '🪵 Ceiling Treatment',
            categoryKey: 'Ceiling Treatment',
            selectedValue: _ceilingStyle,
            onSelect: (v) => setState(() => _ceilingStyle = v),
            delay: 350,
          ),

          _buildStyleSection(
            context,
            title: '🔷 Floor Material',
            categoryKey: 'Floor Material',
            selectedValue: _floorStyle,
            onSelect: (v) => setState(() => _floorStyle = v),
            delay: 400,
          ),

          _buildStyleSection(
            context,
            title: '💎 Counter & Bar Style',
            categoryKey: 'Counter & Bar Style',
            selectedValue: _counterStyle,
            onSelect: (v) => setState(() => _counterStyle = v),
            delay: 450,
          ),

          const Gap(32),

          // Sliders Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🎚️ Fine-Tune Atmosphere',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(16),
                WarmGlassContainer(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      AmbienceSlider(
                        label: 'Ambience Energy',
                        leftLabel: '🧘 Calm',
                        rightLabel: 'Lively 🎉',
                        value: _ambienceIntensity,
                        onChanged: (val) =>
                            setState(() => _ambienceIntensity = val),
                        activeColor: theme.primaryColor,
                      ),
                      const Gap(24),
                      AmbienceSlider(
                        label: 'Natural Light',
                        leftLabel: '🌙 Dim',
                        rightLabel: 'Bright ☀️',
                        value: _naturalLightLevel,
                        onChanged: (val) =>
                            setState(() => _naturalLightLevel = val),
                        activeColor: const Color(0xFFF59E0B),
                      ),
                      const Gap(24),
                      AmbienceSlider(
                        label: 'Vintage Feel',
                        leftLabel: '🔲 Modern',
                        rightLabel: 'Vintage 🕰️',
                        value: _vintageLevel,
                        onChanged: (val) =>
                            setState(() => _vintageLevel = val),
                        activeColor: const Color(0xFF8B5E3C),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 500.ms),

          const Gap(40),
        ],
      ),
    );
  }

  Widget _buildStyleSection(
    BuildContext context, {
    required String title,
    required String categoryKey,
    required String selectedValue,
    required ValueChanged<String> onSelect,
    required int delay,
  }) {
    final theme = Theme.of(context);
    final options = _styleCategories[categoryKey] ?? [];

    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                const Gap(12),
                Flexible(
                  child: Text(
                    selectedValue,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
          const Gap(12),
          SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: options.length,
              separatorBuilder: (context, index) => const Gap(12),
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = selectedValue == option.name;
                return StyleOptionCard(
                  option: option,
                  isSelected: isSelected,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelect(option.name);
                  },
                );
              },
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(
          begin: 0.05,
          end: 0,
          duration: 400.ms,
        );
  }

  // ──────────────────────────────────────────────
  // STEP 4: Review before Generate
  // ──────────────────────────────────────────────
  Widget _buildStep4Review(BuildContext context) {
    final theme = Theme.of(context);
    final details = _buildSelectedDetails();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 90, 24, 160),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image preview
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 200,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(_selectedImageFile!, fit: BoxFit.cover),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.5),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Space',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Ready for transformation',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn().scale(
                begin: const Offset(0.98, 0.98),
                end: const Offset(1, 1),
              ),
          const Gap(24),

          // Mood Selection
          WarmGlassContainer(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  _selectedMood?.icon ?? '☕',
                  style: const TextStyle(fontSize: 40),
                ),
                const Gap(16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mood',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.textTheme.bodySmall?.color
                              ?.withValues(alpha: 0.6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _selectedMood?.name ?? 'Not Selected',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.check, color: theme.primaryColor, size: 20),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms),
          const Gap(16),

          // All details
          Text(
            'Interior Choices',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Gap(12),
          ...details.entries.map((entry) {
            final index = details.keys.toList().indexOf(entry.key);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: WarmGlassContainer(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        entry.key,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.textTheme.bodyMedium?.color
                              ?.withValues(alpha: 0.6),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Gap(12),
                    Flexible(
                      child: Text(
                        entry.value,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              ),
            )
                .animate()
                .fadeIn(delay: Duration(milliseconds: 150 + index * 50))
                .slideX(begin: 0.05, end: 0);
          }),

          const Gap(16),

          // Sliders summary
          WarmGlassContainer(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildSliderSummaryRow(
                  theme,
                  'Ambience',
                  _ambienceIntensity,
                  '🧘',
                  '🎉',
                ),
                const Gap(12),
                _buildSliderSummaryRow(
                  theme,
                  'Natural Light',
                  _naturalLightLevel,
                  '🌙',
                  '☀️',
                ),
                const Gap(12),
                _buildSliderSummaryRow(
                  theme,
                  'Vintage Feel',
                  _vintageLevel,
                  '🔲',
                  '🕰️',
                ),
              ],
            ),
          ).animate().fadeIn(delay: 700.ms),
        ],
      ),
    );
  }

  Widget _buildSliderSummaryRow(
    ThemeData theme,
    String label,
    double value,
    String leftEmoji,
    String rightEmoji,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(leftEmoji),
        const Gap(8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation(theme.primaryColor),
              minHeight: 6,
            ),
          ),
        ),
        const Gap(8),
        Text(rightEmoji),
        const Gap(8),
        SizedBox(
          width: 36,
          child: Text(
            '${(value * 100).round()}%',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.primaryColor,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  // ──────────────────────────────────────────────
  // PROCESSING SCREEN (Cinematic)
  // ──────────────────────────────────────────────
  Widget _buildProcessing(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        // Particle effect background
        const Positioned.fill(
          child: ProcessingParticleEffect(),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated coffee cup icon
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        theme.primaryColor.withValues(alpha: 0.3),
                        theme.primaryColor.withValues(alpha: 0.05),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _processingMessages[_processingStage]['icon'] as String,
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
                )
                    .animate(
                      onPlay: (c) => c.repeat(reverse: true),
                    )
                    .scale(
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1.05, 1.05),
                      duration: 1500.ms,
                    ),
                const Gap(40),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 600),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.2),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Text(
                    _processingMessages[_processingStage]['text'] as String,
                    key: ValueKey(_processingStage),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const Gap(40),
                // Progress bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: _processingProgress,
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                          valueColor: AlwaysStoppedAnimation(theme.primaryColor),
                          minHeight: 4,
                        ),
                      ),
                      const Gap(12),
                      Text(
                        '${(_processingProgress * 100).round()}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white38,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                const Gap(60),
                Text(
                  'Creating your dream café...',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white24,
                    fontStyle: FontStyle.italic,
                  ),
                )
                    .animate(
                      onPlay: (c) => c.repeat(reverse: true),
                    )
                    .fadeIn(duration: 2000.ms)
                    .then()
                    .fadeOut(duration: 2000.ms),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class StyleOption {
  final String name;
  final IconData icon;
  final String emoji;
  final String description;

  const StyleOption(this.name, this.icon, this.emoji, this.description);
}