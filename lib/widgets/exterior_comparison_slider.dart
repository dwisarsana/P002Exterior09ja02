import 'dart:io';
import 'package:flutter/material.dart';

/// A before/after comparison slider.
///
/// [localBeforeImagePath] — path to local file on device (captured / picked).
/// [afterImageUrl]        — network URL of the AI-generated result.
class ExteriorComparisonSlider extends StatefulWidget {
  final String localBeforeImagePath;
  final String afterImageUrl;
  final double height;

  const ExteriorComparisonSlider({
    super.key,
    required this.localBeforeImagePath,
    required this.afterImageUrl,
    this.height = 400,
  });

  @override
  State<ExteriorComparisonSlider> createState() => _ExteriorComparisonSliderState();
}

class _ExteriorComparisonSliderState extends State<ExteriorComparisonSlider> {
  double _position = 0.5;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: widget.height),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 1. Base image to define the size and aspect ratio of the stack.
            // This is invisible (or covered) but drives the Stack's dimensions.
            Image.file(
              File(widget.localBeforeImagePath),
              fit: BoxFit.contain,
            ),

            // 2. The actual comparison overlay
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double width = constraints.maxWidth;
                  if (width <= 0) return const SizedBox.shrink();

                  return Stack(
                    children: [
                      // Background: After (AI result)
                      Positioned.fill(
                        child: Image.network(
                          widget.afterImageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (ctx, child, progress) {
                            if (progress == null) return child;
                            return Container(color: Colors.black26);
                          },
                          errorBuilder: (ctx, err, st) => Container(
                            color: Colors.black54,
                            child: const Center(
                              child: Icon(Icons.broken_image,
                                  color: Colors.white38, size: 48),
                            ),
                          ),
                        ),
                      ),

                      // Foreground: Before (local file) — clipped
                      Positioned.fill(
                        child: ClipRect(
                          clipper: _SliderClipper(_position),
                          child: Image.file(
                            File(widget.localBeforeImagePath),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                      // Draggable divider line + handle
                      Positioned(
                        left: width * _position - 15,
                        top: 0,
                        bottom: 0,
                        width: 30,
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onHorizontalDragUpdate: (details) {
                            setState(() {
                              _position += details.delta.dx / width;
                              _position = _position.clamp(0.0, 1.0);
                            });
                          },
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Divider line
                              Center(
                                child: Container(
                                  width: 2,
                                  color: Colors.white,
                                ),
                              ),
                              // Handle circle
                              Center(
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.25),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.compare_arrows,
                                    size: 18,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Labels
                      Positioned(
                        bottom: 16,
                        left: 16,
                        child: IgnorePointer(
                          child: AnimatedOpacity(
                            opacity: _position > 0.1 ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 200),
                            child: _buildLabel('Before'),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        right: 16,
                        child: IgnorePointer(
                          child: AnimatedOpacity(
                            opacity: _position < 0.9 ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 200),
                            child: _buildLabel('After'),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _SliderClipper extends CustomClipper<Rect> {
  final double position;
  _SliderClipper(this.position);

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, 0, size.width * position, size.height);

  @override
  bool shouldReclip(covariant CustomClipper<Rect> oldClipper) => true;
}
