import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../../core/database/spiritual_reading_model.dart';

class ReflectionCarousel extends StatefulWidget {
  final List<SpiritualReading> readings;
  final ThemeData theme;
  final ColorScheme cs;

  const ReflectionCarousel({
    super.key,
    required this.readings,
    required this.theme,
    required this.cs,
  });

  @override
  State<ReflectionCarousel> createState() => _ReflectionCarouselState();
}

class _ReflectionCarouselState extends State<ReflectionCarousel> {
  late PageController _pageController;
  double _currentPage = 0.0;

  @override
  void initState() {
    super.initState();
    // viewportFraction 0.8 keeps the next/prev cards partially visible
    _pageController = PageController(viewportFraction: 0.8);
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page ?? 0.0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _pageController,
      itemCount: widget.readings.length,
      itemBuilder: (context, index) {
        // Calculate scaling based on how far the page is from the center
        final isSelected = (index - _currentPage).abs() < 0.5;
        final scale = math.max(0.85, 1 - (index - _currentPage).abs() * 0.15);
        final opacity = math.max(0.5, 1 - (index - _currentPage).abs() * 0.5);

        final reading = widget.readings[index];

        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // BIG CARD FOR WORDS
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? widget.cs.surfaceContainerHighest
                          : widget.cs.surfaceContainer,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isSelected
                            ? widget.cs.primary.withValues(alpha: 0.5)
                            : widget.cs.outlineVariant.withValues(alpha: 0.3),
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: widget.cs.shadow.withValues(alpha: 0.1),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: SingleChildScrollView(
                        child: Text(
                          '"${reading.body}"',
                          style: TextStyle(
                            fontSize: 16,
                            color: widget.cs.onSurface.withValues(alpha: 0.9),
                            height: 1.6,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // SMALL BOX FOR VERSES/REFERENCE
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: widget.cs.primaryContainer.withValues(
                      alpha: isSelected ? 1.0 : 0.5,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    reading.reference ?? reading.title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: widget.cs.onPrimaryContainer,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
