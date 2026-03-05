import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/spiritual_provider.dart';
import '../widgets/reflection_carousel.dart';
import '../widgets/spiritual_cards.dart';

class KatolikScreen extends ConsumerWidget {
  const KatolikScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final readingsAsync = ref.watch(spiritualReadingsProvider);

    return readingsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Gagal memuat data: $err')),
      data: (readings) {
        if (readings.isEmpty) {
          return const Center(child: Text('Belum ada konten untuk Katolik.'));
        }

        // Group readings by category
        final renungan = readings
            .where((r) => r.category == 'Renungan')
            .toList();
        final kitabSuci = readings
            .where((r) => r.category == 'Kitab Suci')
            .toList();
        final doaHarian = readings
            .where((r) => r.category == 'Doa Harian')
            .toList();

        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (renungan.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Renungan Hari Ini',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: ReflectionCarousel(
                  readings: renungan,
                  theme: theme,
                  cs: cs,
                ),
              ),
            ],

            const SizedBox(height: 32),

            if (kitabSuci.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Kitab Suci / Ayat',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...kitabSuci.map(
                (kitab) => buildKitabSuciCard(kitab, context, theme, cs),
              ),
            ],

            const SizedBox(height: 32),

            if (doaHarian.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Doa Harian',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...doaHarian.map((doa) => buildPrayerTile(doa, theme, cs)),
            ],
          ],
        );
      },
    );
  }
}
