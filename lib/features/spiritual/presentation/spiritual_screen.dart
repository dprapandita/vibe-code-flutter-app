import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/spiritual_provider.dart';
import 'screens/islam_screen.dart';
import 'screens/kristen_screen.dart';
import 'screens/katolik_screen.dart';

// Re-export providers for convenience if needed elsewhere
export 'providers/spiritual_provider.dart';

class SpiritualScreen extends ConsumerWidget {
  const SpiritualScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final selectedReligion = ref.watch(selectedReligionProvider);

    final religions = ['Islam', 'Kristen', 'Katolik'];
    final icons = ['☪️', '✝️', '⛪'];

    return Scaffold(
      appBar: AppBar(title: const Text('Spirit Library'), centerTitle: true),
      body: Column(
        children: [
          // ─── RELIGION SELECTOR (TOP) ───
          Container(
            height: 60,
            color: theme.scaffoldBackgroundColor,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: religions.length,
              itemBuilder: (context, index) {
                final religion = religions[index];
                final isSelected = selectedReligion == religion;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Text(
                      icons[index],
                      style: const TextStyle(fontSize: 16),
                    ),
                    label: Text(
                      religion,
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected ? cs.onPrimary : cs.onSurface,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        ref
                            .read(selectedReligionProvider.notifier)
                            .setReligion(religion);
                      }
                    },
                    selectedColor: cs.primary,
                    backgroundColor: cs.surfaceContainerHighest.withValues(
                      alpha: 0.3,
                    ),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                );
              },
            ),
          ),

          // ─── CONTENT AREA (PER-RELIGION SCREEN) ───
          Expanded(
            child: switch (selectedReligion) {
              'Islam' => const IslamScreen(),
              'Kristen' => const KristenScreen(),
              'Katolik' => const KatolikScreen(),
              _ => const Center(child: Text('Pilih agama.')),
            },
          ),
        ],
      ),
    );
  }
}
