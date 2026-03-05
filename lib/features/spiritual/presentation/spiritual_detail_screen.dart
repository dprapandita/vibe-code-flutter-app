import 'package:flutter/material.dart';
import '../../../../core/database/spiritual_reading_model.dart';

class SpiritualDetailScreen extends StatelessWidget {
  final SpiritualReading reading;

  const SpiritualDetailScreen({super.key, required this.reading});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(
          reading.category,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Chapter Header (Title and Reference)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: cs.outlineVariant.withValues(alpha: 0.5),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reading.title,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: cs.onSurface,
                      height: 1.3,
                    ),
                  ),
                  if (reading.reference != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        reading.reference!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: cs.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Main Content Body (Verses)
            // Using SelectableText so users can copy the verses.
            SelectableText(
              reading.body,
              style: TextStyle(
                fontSize: 16,
                height: 1.8, // Comfortable line height for reading
                color: cs.onSurface.withValues(alpha: 0.9),
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.left, // Left-aligned for long texts
            ),

            const SizedBox(height: 64), // Bottom padding
          ],
        ),
      ),
    );
  }
}
