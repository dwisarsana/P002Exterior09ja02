import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:exterior_ai/core/constants.dart';
import 'package:exterior_ai/widgets/exterior_comparison_slider.dart';
import 'package:exterior_ai/widgets/glow_button.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class ResultScreen extends StatefulWidget {
  /// Path to the locally-uploaded image file (from camera / gallery).
  final String localImagePath;

  /// URL of the AI-generated result image.
  final String resultImageUrl;

  final String styleName;
  final String moodName;
  final Map<String, String>? details;

  const ResultScreen({
    super.key,
    required this.localImagePath,
    required this.resultImageUrl,
    required this.styleName,
    required this.moodName,
    this.details,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  bool _isSaved = false;
  bool _showDetails = false;
  bool _revealComplete = false;
  bool _isImmersiveMode = false;
  late AnimationController _revealController;
  late Animation<double> _revealAnimation;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _revealAnimation = CurvedAnimation(
      parent: _revealController,
      curve: Curves.easeInOutCubic,
    );

    // Start the cinematic reveal animation
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _revealController.forward().then((_) {
        if (mounted) {
          setState(() => _revealComplete = true);
          // Auto-save to journal after reveal animation finishes
          _saveToJournal();
        }
      });
    });
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  Future<void> _saveToJournal() async {
    if (_isSaved) return;
    HapticFeedback.mediumImpact();

    final prefs = await SharedPreferences.getInstance();
    final List<String> historyList =
        prefs.getStringList(AppConstants.keyHistoryItems) ?? [];

    final newItem = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'date': DateTime.now().toIso8601String(),
      'localImagePath': widget.localImagePath,
      'imageUrl': widget.resultImageUrl,
      'styleName': widget.styleName,
      'moodName': widget.moodName,
      'details': widget.details,
    };

    historyList.add(jsonEncode(newItem));
    await prefs.setStringList(AppConstants.keyHistoryItems, historyList);

    if (mounted) {
      setState(() => _isSaved = true);
    }
  }

  Future<void> _shareImage() async {
    HapticFeedback.lightImpact();
    try {
      final response = await Dio().get(
        widget.resultImageUrl,
        options: Options(responseType: ResponseType.bytes),
      );
      final temp = await getTemporaryDirectory();
      final path = '${temp.path}/exterior_ai_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final file = File(path);
      await file.writeAsBytes(response.data);
      
      await Share.shareXFiles(
        [XFile(path)],
        text: 'Check out my exterior redesign with Exterior AI! 🏠✨ #ExteriorAI',
      );
    } catch (e) {
      debugPrint('Error sharing: $e');
    }
  }

  Future<void> _downloadImage() async {
    HapticFeedback.lightImpact();
    
    // Request permission (mostly for Android)
    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        _showToast('Storage permission required');
        return;
      }
    }

    try {
      final response = await Dio().get(
        widget.resultImageUrl,
        options: Options(responseType: ResponseType.bytes),
      );
      
      final result = await ImageGallerySaver.saveImage(
        Uint8List.fromList(response.data),
        quality: 100,
        name: "ExteriorAI_${DateTime.now().millisecondsSinceEpoch}",
      );

      if (result['isSuccess'] == true) {
        _showToast('Saved to Gallery! 📸');
      } else {
        _showToast('Failed to save image');
      }
    } catch (e) {
      debugPrint('Error downloading: $e');
      _showToast('Error saving to gallery');
    }
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localFile = File(widget.localImagePath);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Cinematic Reveal: Before fades → After sweeps right ──
          AnimatedBuilder(
            animation: _revealAnimation,
            builder: (context, child) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  // Original (local file) — fades out
                  Opacity(
                    opacity: (1 - _revealAnimation.value).clamp(0.0, 1.0),
                    child: Image.file(localFile, fit: BoxFit.cover),
                  ),
                  // Result (network URL) — sweeps in from left
                  ClipRect(
                    clipper: _RevealClipper(_revealAnimation.value),
                    child: Image.network(
                      widget.resultImageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (ctx, child, progress) {
                        if (progress == null) return child;
                        return const ColoredBox(color: Colors.black26);
                      },
                      errorBuilder: (ctx, err, st) => const ColoredBox(
                        color: Colors.black54,
                        child: Center(
                          child: Icon(Icons.broken_image,
                              color: Colors.white38, size: 48),
                        ),
                      ),
                    ),
                  ),
                  // Shimmer sweep line
                  if (!_revealComplete)
                    Positioned(
                      left: MediaQuery.of(context).size.width *
                              _revealAnimation.value -
                          2,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 4,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0),
                              Colors.white.withValues(alpha: 0.8),
                              Colors.white.withValues(alpha: 0),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: theme.primaryColor.withValues(alpha: 0.6),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          // ── After reveal: interactive comparison slider ──
          if (_revealComplete)
            Positioned.fill(
              child: GestureDetector(
                onDoubleTap: () {
                  HapticFeedback.mediumImpact();
                  setState(() => _isImmersiveMode = !_isImmersiveMode);
                },
                child: ExteriorComparisonSlider(
                  localBeforeImagePath: widget.localImagePath,
                  afterImageUrl: widget.resultImageUrl,
                  height: double.infinity,
                ),
              ),
            ).animate().fadeIn(duration: 800.ms),

          // Top gradient
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 140,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.6),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Top Actions
          if (!_isImmersiveMode)
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCircleAction(
                    Icons.arrow_back_ios_new,
                    () => Navigator.of(context).pop(),
                  ),
                  Row(
                    children: [
                      _buildCircleAction(
                        Icons.share_outlined,
                        _shareImage,
                      ),
                      const Gap(8),
                      _buildCircleAction(
                        _showDetails ? Icons.close : Icons.info_outline,
                        () {
                          HapticFeedback.lightImpact();
                          setState(() => _showDetails = !_showDetails);
                        },
                      ),
                    ],
                  ),
                ],
              )
                  .animate()
                  .fadeIn(delay: 500.ms)
                  .slideY(begin: -0.3, end: 0),
            ),

          // Before/After label
          if (_revealComplete)
            Positioned(
              top: MediaQuery.of(context).padding.top + 60,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                  ),
                  child: const Text(
                    '← Before  |  After →',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: 1200.ms),
            ),

          // Details overlay
          if (_showDetails)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _showDetails = false),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.7),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: SafeArea(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 80, 24, 100),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Design Details',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Gap(24),
                            if (widget.details != null)
                              ...widget.details!.entries.map((e) {
                                return Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          e.key,
                                          style: const TextStyle(
                                            color: Colors.white54,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      const Gap(12),
                                      Flexible(
                                        child: Text(
                                          e.value,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          textAlign: TextAlign.right,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ).animate().fadeIn(duration: 300.ms),

          // Bottom panel
          if (_revealComplete && !_isImmersiveMode)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.8),
                      Colors.black.withValues(alpha: 0.95),
                    ],
                    stops: const [0, 0.3, 1],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.styleName,
                                    style: theme.textTheme.headlineSmall
                                        ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  const Gap(4),
                                  Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: theme.primaryColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const Gap(8),
                                      Text(
                                        widget.moodName,
                                        style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.7),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.1),
                                ),
                              ),
                              child: Text(
                                _formatDate(DateTime.now()),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Gap(20),
                        Row(
                          children: [
                            Expanded(
                              child: GlowButton(
                                text: 'Recraft',
                                onPressed: () => Navigator.of(context).pop(),
                                isPrimary: false,
                                height: 50,
                                icon: Icons.refresh,
                              ),
                            ),
                            const Gap(12),
                            Expanded(
                              child: GlowButton(
                                text: _isSaved ? 'Saved ✓' : 'Save',
                                onPressed: _saveToJournal,
                                icon: _isSaved
                                    ? Icons.check_circle
                                    : Icons.bookmark_add,
                                height: 50,
                              ),
                            ),
                            const Gap(12),
                            _buildCircleAction(
                              Icons.download_rounded,
                              _downloadImage,
                              size: 50,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
                .animate()
                .slideY(begin: 0.3, end: 0, duration: 800.ms, delay: 800.ms)
                .fadeIn(delay: 800.ms),
        ],
      ),
    );
  }

  Widget _buildCircleAction(IconData icon, VoidCallback onTap,
      {double size = 44}) {
    return Material(
      color: Colors.black.withValues(alpha: 0.3),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: Colors.white, size: size * 0.45),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _RevealClipper extends CustomClipper<Rect> {
  final double progress;
  _RevealClipper(this.progress);

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * progress, size.height);

  @override
  bool shouldReclip(covariant _RevealClipper oldClipper) =>
      oldClipper.progress != progress;
}